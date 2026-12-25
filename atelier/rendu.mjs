// Calcule les scènes GLSL dans Chrome sans interface et écrit une planche PNG par scène.
// Usage : node atelier/rendu.mjs [--dossier=<sortie>] [--images=N] scene [scene...]
import { spawn } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, writeFileSync, rmSync } from "node:fs";
import { dirname, join } from "node:path";
import { tmpdir } from "node:os";
import { fileURLToPath } from "node:url";

const ICI = dirname(fileURLToPath(import.meta.url));
const SCENES = JSON.parse(readFileSync(join(ICI, "scenes.json"), "utf8"));
const args = process.argv.slice(2);
const option = (nom, defaut) => args.find((a) => a.startsWith(`--${nom}=`))?.split("=").slice(1).join("=") ?? defaut;
const choix = args.filter((a) => !a.startsWith("--"));
const DOSSIER = option("dossier", join(ICI, "planches"));
const CHROME = process.env.CHROME ?? [
  "C:/Program Files/Google/Chrome/Application/chrome.exe", "/usr/bin/google-chrome",
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"].find(existsSync);

const profil = join(tmpdir(), `atelier-chrome-${process.pid}`);
process.on("exit", () => chrome.kill());
const chrome = spawn(CHROME, ["--headless=new", "--remote-debugging-port=0", `--user-data-dir=${profil}`,
  `--use-angle=${option("angle", "d3d11")}`, "--ignore-gpu-blocklist", "--enable-unsafe-swiftshader", "--no-first-run", "about:blank"]);
const adresse = await new Promise((ok, non) => {
  let journal = "";
  const delai = setTimeout(() => non(new Error("Chrome ne répond pas\n" + journal)), 20000);
  chrome.stderr.on("data", (d) => {
    journal += d;
    const m = journal.match(/ws:\/\/[^\s]+/);
    if (m) { clearTimeout(delai); ok(m[0]); }
  });
});

const port = new URL(adresse).port;
const page = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find((c) => c.type === "page");
const ws = new WebSocket(page.webSocketDebuggerUrl);
await new Promise((ok) => (ws.onopen = ok));
let id = 0;
const attente = new Map();
ws.onmessage = (m) => {
  const r = JSON.parse(m.data);
  attente.get(r.id)?.(r);
};
async function evalue(expression) {
  const n = ++id;
  const r = await new Promise((ok) => {
    attente.set(n, ok);
    ws.send(JSON.stringify({ id: n, method: "Runtime.evaluate", params: { expression, awaitPromise: true, returnByValue: true } }));
  });
  const e = r.result?.exceptionDetails;
  if (e) throw new Error(e.exception?.description ?? e.text);
  return r.result.result.value;
}

await evalue(`
window.prepare = async (w, h, frag, art) => {
  const c = document.createElement("canvas"); c.width = w; c.height = h;
  const g = c.getContext("webgl2", { preserveDrawingBuffer: true, antialias: false });
  const p = g.createProgram();
  for (const [t, s] of [[g.VERTEX_SHADER, "#version 300 es\\nin vec2 a;void main(){gl_Position=vec4(a,0,1);}"], [g.FRAGMENT_SHADER, frag]]) {
    const o = g.createShader(t); g.shaderSource(o, s); g.compileShader(o);
    if (!g.getShaderParameter(o, g.COMPILE_STATUS)) throw new Error("shader : " + (g.getShaderInfoLog(o) || "journal vide, contexte perdu : " + g.isContextLost()));
    g.attachShader(p, o);
  }
  g.linkProgram(p); if (!g.getProgramParameter(p, g.LINK_STATUS)) throw new Error(g.getProgramInfoLog(p));
  g.useProgram(p);
  g.bindBuffer(g.ARRAY_BUFFER, g.createBuffer());
  g.bufferData(g.ARRAY_BUFFER, new Float32Array([-1,-1,3,-1,-1,3]), g.STATIC_DRAW);
  g.enableVertexAttribArray(0); g.vertexAttribPointer(g.getAttribLocation(p, "a"), 2, g.FLOAT, false, 0, 0);
  if (art) {
    const im = new Image(); im.src = art; await im.decode();
    g.pixelStorei(g.UNPACK_FLIP_Y_WEBGL, true);
    g.bindTexture(g.TEXTURE_2D, g.createTexture());
    g.texImage2D(g.TEXTURE_2D, 0, g.RGBA, g.RGBA, g.UNSIGNED_BYTE, im);
    g.generateMipmap(g.TEXTURE_2D);
    g.texParameteri(g.TEXTURE_2D, g.TEXTURE_MIN_FILTER, g.LINEAR_MIPMAP_LINEAR);
  }
  g.uniform2f(g.getUniformLocation(p, "R"), w, h);
  Object.assign(window, { c, g, uu: g.getUniformLocation(p, "u") });
};
window.planche = (n, cols) => {
  const s = document.createElement("canvas"); s.width = c.width * cols; s.height = c.height * Math.ceil(n / cols);
  const x = s.getContext("2d");
  for (let i = 0; i < n; i++) {
    g.uniform1f(uu, i / n); g.drawArrays(g.TRIANGLES, 0, 3);
    x.drawImage(c, (i % cols) * c.width, Math.floor(i / cols) * c.height);
  }
  return s.toDataURL("image/png").split(",")[1];
};
0`);

mkdirSync(DOSSIER, { recursive: true });
const commun = readFileSync(join(ICI, "scenes/_commun.glsl"), "utf8");
try {
  for (const nom of choix.length ? choix : Object.keys(SCENES)) {
    const { w, h, images, colonnes, art, glsl = nom, defs = {} } = SCENES[nom];
    const n = Number(option("images", images)), t0 = Date.now();
    const reglages = Object.entries(defs).map(([k, v]) => `#define ${k} ${v}\n`).join("");
    const frag = commun + reglages + readFileSync(join(ICI, `scenes/${glsl}.glsl`), "utf8");
    const illu = art && `data:image/png;base64,${readFileSync(join(ICI, art)).toString("base64")}`;
    await evalue(`prepare(${w}, ${h}, ${JSON.stringify(frag)}, ${JSON.stringify(illu ?? null)})`);
    const png = await evalue(`planche(${n}, ${Math.min(colonnes, n)})`);
    writeFileSync(join(DOSSIER, `${nom}.png`), Buffer.from(png, "base64"));
    console.log(`${nom} : ${n} images ${w}x${h} en ${((Date.now() - t0) / 1000).toFixed(1)} s`);
  }
} finally {
  ws.close();
  chrome.kill();
  await new Promise((ok) => setTimeout(ok, 500));
  try { rmSync(profil, { recursive: true, force: true }); } catch {}
}

// Bannière : une nef gothique sans fin, l'éclipse de Dark Souls au bout. La caméra avance d'une travée par boucle.
const float P = 4.2, W = 2.3, S = 2.6;
vec2 map(vec3 p) {
  float zc = mod(p.z + P * .5, P) - P * .5;
  float n = ogive(p.xy, W, S);
  float mur = -n;
  float zb = mod(p.z, P) - P * .5;
  float fen = ogive(vec2(zb, p.y - .55), 1.15, 1.35);
  mur = max(mur, -max(fen, -(abs(p.x) - W + .3)));
  mur = max(mur, abs(p.x) - W - .7);
  float nerv = max(-(n + .2), abs(zc) - .17);
  nerv = max(nerv, n - .1);
  vec3 q = vec3(abs(p.x) - W + .12, p.y, zc);
  float fut = length(q.xz) - .3;
  float base = min(cyl(q - vec3(0, .2, 0), .5, .2), cyl(q - vec3(0, S - .02, 0), .46, .13));
  vec2 d = vec2(min(min(mur, nerv), min(fut, base)), 1.);
  vec2 dalle = abs(fract(vec2(p.x, p.z / P * 4.) + .5) - .5);
  float sol = p.y + .02 * smoothstep(.04, .0, min(dalle.x, dalle.y));
  return pose(d, vec2(sol, 2.));
}
vec2 astre(vec2 q) {
  float r = length(q), a = atan(q.y, q.x) / TAU + .5;
  float fl = fbm(vec3(a * 16., r * 5. - u * 6., 3.), vec3(16, 6, 64));
  float cou = sat(1. - (r - .19) / (.14 + fl * .6)) * step(.19, r);
  float bord = smoothstep(.04, .0, abs(r - .2));
  return vec2(sat(cou * cou * .75 + bord * 1.3) * step(.185, r), 1. - smoothstep(.27, .205, r) * .95);
}
vec2 rendu(vec2 p) {
  vec2 px = (p * R.y + R) * .5;
  vec3 ro = vec3(sin(u * TAU) * .05, 1.35 + sin(u * TAU * 2.) * .02, u * P);
  vec2 q = p - vec2(.95, -.16);
  vec3 rd = normalize(vec3(q, 1.25));
  vec2 h = marche(ro, rd, 10.2 / rd.z);
  vec2 c = astre(q - vec2(0, .2));
  if (h.x > 0.) {
    vec3 x = ro + rd * h.x, n = normale(x);
    vec3 K = normalize(vec3(-.75, .62, -.25));
    float k = max(dot(n, K), 0.) * ombre(x + n * .02, K, 9., 14.);
    float ao = creux(x, n);
    // Contre-jour de l'éclipse : les arêtes tournées vers l'axe de la nef s'allument.
    vec3 A = normalize(vec3(0., 1.9, x.z + 7.) - x);
    float cont = max(dot(n, A), 0.) * (.35 + .65 * pow(sat(1. + dot(rd, n)), 1.5));
    float l = .035 * ao + .6 * k * ao + .95 * cont * ao;
    float rg = sat(cont * 2.2 - k * 1.5) * smoothstep(2., 10., h.x);
    if (h.y > 1.5) {
      vec3 rr = reflect(rd, n);
      float miroir = smoothstep(.2, .03, abs(rr.x / rr.z)) * smoothstep(2., 12., h.x);
      l += .55 * miroir * (.6 + .4 * bruit(vec3(x.x * 6., (x.z) * 4. / P * 4., 1.), vec3(64, 16, 64)));
      rg = max(rg, miroir * .9);
    }
    c = vec2(l, rg);
  }
  c.x *= mix(.16, 1., smoothstep(-1.3, .35, p.x + max(-p.y - .3, 0.) * 1.6));
  float e = etincelles(px, 46, vec2(R.x * .3, R.x), R.y * 1.05, 3.);
  if (e > .05) c = vec2(.66 + e * .1, 1.);
  return c;
}

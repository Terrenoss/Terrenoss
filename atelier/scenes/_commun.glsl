#version 300 es
// Boîte à outils partagée par toutes les scènes : bruit, volumes, marche de rayon, tramage.
precision highp float;
precision highp int;
uniform vec2 R;        // taille de l'image, en pixels de scène
uniform float u;       // phase de la boucle, 0..1 : toute animation doit revenir au départ à 1
uniform sampler2D art; // illustration éventuelle (cartes, plan de jeu)
out vec4 sortie;

#define PI 3.14159265
#define TAU 6.2831853
#define sat(x) clamp(x, 0., 1.)

mat2 rot(float a) { float c = cos(a), s = sin(a); return mat2(c, -s, s, c); }
float h11(float n) { return fract(sin(n * 127.1) * 43758.5453); }
float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float h31(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }

// Bruit de valeur périodique : per donne la période entière de chaque axe (pour boucler sans saut).
float bruit(vec3 p, vec3 per) {
  vec3 i = floor(p), f = fract(p);
  f = f * f * (3. - 2. * f);
  float n = 0.;
  for (int k = 0; k < 8; k++) {
    vec3 o = vec3(k & 1, (k >> 1) & 1, (k >> 2) & 1);
    vec3 w = mix(1. - f, f, o);
    n += h31(mod(i + o, per)) * w.x * w.y * w.z;
  }
  return n;
}
float fbm(vec3 p, vec3 per) {
  float a = .5, s = 0.;
  for (int k = 0; k < 4; k++) { s += a * bruit(p, per); p *= 2.; per *= 2.; a *= .5; }
  return s;
}

float boite(vec3 p, vec3 b, float r) { vec3 q = abs(p) - b + r; return length(max(q, 0.)) + min(max(q.x, max(q.y, q.z)), 0.) - r; }
float boite2(vec2 p, vec2 b) { vec2 q = abs(p) - b; return length(max(q, 0.)) + min(max(q.x, q.y), 0.); }
float cyl(vec3 p, float r, float h) { vec2 d = vec2(length(p.xz) - r, abs(p.y) - h); return min(max(d.x, d.y), 0.) + length(max(d, 0.)); }
float tore(vec3 p, float R1, float r) { return length(vec2(length(p.xz) - R1, p.y)) - r; }
float capsule(vec3 p, vec3 a, vec3 b, float r) { vec3 q = p - a, d = b - a; return length(q - d * sat(dot(q, d) / dot(d, d))) - r; }
float ellipsoide(vec3 p, vec3 r) { float k = length(p / r); return k * (k - 1.) / length(p / (r * r)); }
float smin(float a, float b, float k) { float h = max(k - abs(a - b), 0.) / k; return min(a, b) - h * h * k * .25; }
vec2 pose(vec2 a, vec2 b) { return a.x < b.x ? a : b; }

// Murs de donjon : distance au joint le plus proche, et numéro du moellon.
vec3 moellons(vec2 p, vec2 t) {
  float r = floor(p.y / t.y);
  p.x += t.x * (.5 * mod(r, 2.) + .3 * h11(r));
  vec2 c = floor(p / t), f = t * (.5 - abs(fract(p / t) - .5));
  return vec3(min(f.x, f.y), c);
}
float ogive(vec2 p, float w, float s) { // baie en arc brisé : demi-largeur w, départ de l'arc à la hauteur s
  p.x = abs(p.x);
  return p.y < s ? max(p.x - w, -p.y - 9.) : length(vec2(p.x + w * .55, p.y - s)) - w * 1.55;
}
// Flamme de torche vue de face : q en unités de flamme (base en 0, pointe vers 1). Rend clarté et rouge.
vec2 torche(vec2 q, float graine) {
  if (q.y < -.1 || q.y > 1.3 || abs(q.x) > .8) return vec2(0.);
  float n = fbm(vec3(q.x * 2.2 + graine, q.y * 1.6 - u * 8., graine), vec3(64, 8, 64));
  float w = .5 * pow(sat(1. - q.y / 1.15), .7) * smoothstep(-.1, .12, q.y);
  float f = sat(1. - abs(q.x + (n - .5) * .7 * q.y) / max(w * (.45 + n), .001));
  return f <= 0. ? vec2(0.) : vec2(.45 + f * .75, smoothstep(.75, .35, f));
}
float vacille(float g) { return .86 + .14 * sin(u * TAU * 3. + g) * sin(u * TAU * 5. + g * 2.); }

// Chaque scène définit : map (distance, matière) et rendu (clarté 0..1, part de rouge 0..1).
vec2 map(vec3 p);
vec2 rendu(vec2 p);

vec2 marche(vec3 ro, vec3 rd, float tmax) {
  float t = .02;
  for (int i = 0; i < 160; i++) {
    vec2 d = map(ro + rd * t);
    if (d.x < .0008 * t + .0004) return vec2(t, d.y);
    t += d.x * .85;
    if (t > tmax) break;
  }
  return vec2(-1.);
}
vec3 normale(vec3 p) {
  vec2 e = vec2(.0015, -.0015);
  return normalize(e.xyy * map(p + e.xyy).x + e.yyx * map(p + e.yyx).x + e.yxy * map(p + e.yxy).x + e.xxx * map(p + e.xxx).x);
}
float ombre(vec3 ro, vec3 rd, float tmax, float k) {
  float s = 1., t = .03;
  for (int i = 0; i < 48; i++) {
    float d = map(ro + rd * t).x;
    s = min(s, k * d / t);
    t += clamp(d, .02, .4);
    if (s < .003 || t > tmax) break;
  }
  return sat(s);
}
float creux(vec3 p, vec3 n) {
  float o = 0., a = 1.;
  for (int i = 1; i < 6; i++) { float h = .06 * float(i); o += (h - map(p + n * h).x) * a; a *= .75; }
  return sat(1. - 1.8 * o);
}
mat3 regard(vec3 ro, vec3 ta) {
  vec3 f = normalize(ta - ro), r = normalize(cross(vec3(0, 1, 0), f));
  return mat3(r, cross(f, r), f);
}

// Étincelles d'un pixel : n points qui montent (ou tombent) en boucle dans le cadre.
float etincelles(vec2 px, int n, vec2 zone, float haut, float graine) {
  float s = 0.;
  for (int i = 0; i < n; i++) {
    float f = float(i) + graine, tours = 1. + floor(h11(f * 3.1) * 2.);
    float t = fract(u * tours + h11(f));
    vec2 c = vec2(mix(zone.x, zone.y, h11(f + 7.3)) + sin(t * TAU + f) * 5., -4. + t * haut);
    vec2 d = abs(floor(px) - floor(c));
    if (max(d.x, d.y) < .5) s = max(s, 1. - t * .6);
  }
  return s;
}

const float B[64] = float[64](0.,32.,8.,40.,2.,34.,10.,42.,48.,16.,56.,24.,50.,18.,58.,26.,12.,44.,4.,36.,14.,46.,6.,38.,60.,28.,52.,20.,62.,30.,54.,22.,3.,35.,11.,43.,1.,33.,9.,41.,51.,19.,59.,27.,49.,17.,57.,25.,15.,47.,7.,39.,13.,45.,5.,37.,63.,31.,55.,23.,61.,29.,53.,21.);

const vec3 NOIR = vec3(8, 8, 10) / 255.;
const vec3 OR0 = vec3(92, 70, 36) / 255.;
const vec3 OR1 = vec3(200, 170, 110) / 255.;
const vec3 BLANC = vec3(240, 230, 210) / 255.;
const vec3 ROUGE0 = vec3(92, 14, 22) / 255.;
const vec3 ROUGE1 = vec3(211, 32, 44) / 255.;

void main() {
  vec2 px = vec2(gl_FragCoord.x, gl_FragCoord.y);
  vec2 c = vec2(0.);
  float w = 0.;
  for (int k = 0; k < 4; k++) {
    vec2 o = (vec2(k & 1, k >> 1) - .5) * .5;
    vec2 v = rendu((2. * (px + o) - R) / R.y);
    c += vec2(v.x, v.y * (v.x + .001));
    w += v.x + .001;
  }
  float l = sat(c.x / 4.), rg = c.y / w;
  ivec2 q = ivec2(px) & 7;
  float seuil = (B[q.y * 8 + q.x] + .5) / 64.;
  bool rouge = rg > .15 + .7 * seuil;
  // Trois paliers entre quatre couleurs, départagés par la matrice de tramage.
  float n = l * 3., b = floor(n), t = fract(n) > seuil ? b + 1. : b;
  vec3 col = t < .5 ? NOIR : t < 1.5 ? (rouge ? ROUGE0 : OR0) : t < 2.5 ? (rouge ? ROUGE1 : OR1) : BLANC;
  if (rouge && t > 2.5 && l < .97) col = ROUGE1;
  sortie = vec4(col, 1.);
}

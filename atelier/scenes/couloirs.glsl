// Practice Tool d'Inside the Backrooms : couloirs sans fin, et les zones de déclenchement affichées en fil de fer rouge.
const float P = 5.2;
vec2 map(vec3 p) {
  float z = mod(p.z, P) - P * .5, x = abs(p.x);
  float mur = 2.05 - x;
  mur = max(mur, -max(abs(z + sign(p.x) * .55) - .95, p.y - 2.25));
  mur = max(mur, x - 2.3);
  float fond = 5.6 - x;
  float lin = max(boite2(vec2(z - P * .5 + step(0., z) * 0., p.y - 2.75), vec2(.16, .25)), x - 2.05);
  float zl = mod(p.z + P * .5, P) - P * .5;
  lin = max(boite2(vec2(zl, p.y - 2.85), vec2(.14, .3)), x - 2.1);
  float pil = boite2(vec2(x - 3.9, zl), vec2(.3, .3));
  vec2 d = vec2(min(min(mur, fond), min(lin, pil)), 1.);
  d = pose(d, vec2(p.y, 2.));
  return pose(d, vec2(3. - p.y, 3.));
}
float dalle(vec3 x) {
  vec2 q = vec2(x.x, mod(x.z, P) - P * .5);
  return step(max(abs(q.x) - .62, abs(q.y) - .32), 0.);
}
float fil(vec3 ro, vec3 rd, vec3 c, vec3 b, float tmax) {
  vec3 m = 1. / rd, n = m * (ro - c), k = abs(m) * b, t1 = -n - k, t2 = -n + k;
  float a = max(max(t1.x, t1.y), t1.z), z = min(min(t2.x, t2.y), t2.z), s = 0.;
  if (a > z || z < 0.) return 0.;
  for (int i = 0; i < 2; i++) {
    float t = i == 0 ? a : z;
    if (t < 0. || t > tmax) continue;
    vec3 q = abs(ro + rd * t - c) / b;
    vec3 e = step(1. - .012 * t / b * .5, q);
    if (e.x + e.y + e.z > 1.5) s = 1.;
  }
  return s;
}
vec2 rendu(vec2 p) {
  vec3 ro = vec3(.35 * sin(u * TAU), 1.55 + .035 * abs(sin(u * TAU * 3.)), u * P);
  vec3 rd = normalize(vec3(p - vec2(.7, .05), 1.25));
  rd.xz *= rot(-.09 * cos(u * TAU)); rd.xy *= rot(.012 * sin(u * TAU * 3.));
  vec2 h = marche(ro, rd, 40.);
  float tm = h.x > 0. ? h.x : 40.;
  vec2 c = vec2(0.);
  if (h.x > 0.) {
    vec3 x = ro + rd * h.x, n = normale(x);
    float l = 0.;
    for (float i = -1.; i <= 1.; i++) {
      vec3 b = vec3(0, 2.95, (floor(x.z / P) + .5 + i) * P) - x;
      float gr = mod(floor(x.z / P) + i, 1.) == 0. ? 1. : 1.;
      l += max(dot(n, normalize(b)), 0.) * gr / (1. + dot(b, b) * .16);
    }
    float ao = creux(x, n);
    l = (.1 + .95 * l) * ao;
    if (h.y < 1.5) {
      float a = abs(n.x) > .5 ? x.z : x.x;
      l *= .82 + .3 * step(.5, fract(a * 2.6));
      l *= x.y < .16 ? .45 : 1.;
    } else if (h.y < 2.5) l *= .55 + .35 * h21(floor(vec2(x.x * 9., mod(x.z, P) * 9.)));
    else {
      vec2 g = abs(fract(vec2(x.x / 1.24 + .5, mod(x.z, P) / P * 8.)) - .5);
      l = dalle(x) > .5 ? 1.2 : (.3 + l * .3) * (max(g.x, g.y) > .46 ? .4 : 1.);
    }
    l *= exp(-h.x * .075) * 1.25;
    c = vec2(l, 0.);
  }
  for (float i = 0.; i < 5.; i++) {
    float z = (floor(ro.z / P) + i) * P + P * .5, s = mod(i + floor(ro.z / P), 1.);
    if (fil(ro, rd, vec3(2.17, 1.13, z - .55), vec3(.3, 1.1, .92), tm + .4) > .5) c = vec2(.7, 1.);
    if (fil(ro, rd, vec3(-2.17, 1.13, z + .55), vec3(.3, 1.1, .92), tm + .4) > .5) c = vec2(.7, 1.);
  }
  c.x *= mix(.42, 1., smoothstep(-3.6, -.6, p.x + max(p.y, -.2) * .8));
  return c;
}

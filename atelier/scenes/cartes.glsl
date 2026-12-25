// Ascensio : les vraies cartes du jeu (atlas à trois faces), qui se retournent l'une après l'autre.
const float N = 7.;
vec3 carte(vec3 p, float i) {
  float a = (i - 3.) * .135;
  p -= vec3(0, -4.6, .06 * i);
  p.xy *= rot(a);
  p.y -= 5.55 + .06 * sin(u * TAU + i);
  float t = smoothstep(0., .16, fract(u * 1. - i / N)) + smoothstep(.5, .66, fract(u - i / N));
  p.y -= .22 * sin(PI * fract(min(t, 1.999)));
  p.xz *= rot(PI * t);
  return p;
}
vec2 map(vec3 p) {
  vec2 d = vec2(1e3, 0.);
  for (float i = 0.; i < N; i++) d = pose(d, vec2(boite(carte(p, i), vec3(.5, .86, .012), .01) * .7, i + 1.));
  return d;
}
vec2 rendu(vec2 p) {
  vec3 ro = vec3(-.4, 1.15, -7.), ta = vec3(0, .82, 0);
  vec3 rd = regard(ro, ta) * normalize(vec3(p - vec2(1.0, -.04), 5.2));
  vec2 h = marche(ro, rd, 14.);
  if (h.x < 0.) { // cercle gravé : anneaux, graduations et étoile à sept branches
    vec2 q = p - vec2(1., -.62); float r = length(q), a = atan(q.y, q.x) / TAU + u / 7.;
    float t = min(abs(r - 1.42), min(abs(r - 1.27), abs(r - .78)));
    if (r > 1.27 && r < 1.42) t = min(t, abs(fract(a * 42.) - .5) * r * TAU / 42. + .001);
    for (float i = 0.; i < 7.; i++) {
      float b = (i / 7. - u / 7.) * TAU, e = b + TAU * 3. / 7.;
      vec2 A = vec2(cos(b), sin(b)) * 1.27, D = vec2(cos(e), sin(e)) * 1.27 - A, w = q - A;
      t = min(t, length(w - D * sat(dot(w, D) / dot(D, D))));
    }
    return vec2(.42 * smoothstep(.022, .008, t) + .16 * smoothstep(1.7, .3, r), .8);
  }
  vec3 x = ro + rd * h.x, n = normale(x), L = normalize(vec3(-.4, .5, -.8));
  float i = h.y - 1.;
  vec3 q = carte(x, i);
  float k = .35 + .75 * max(dot(n, L), 0.) * ombre(x + n * .02, L, 3., 10.);
  vec2 uv = q.xy / vec2(1., 1.72) + .5;
  float face = q.z > 0. ? 2. : mod(i, 2.);
  if (q.z > 0.) uv.x = 1. - uv.x;
  vec2 b = abs(uv - .5);
  if (max(b.x, b.y * 1.) > .485) return vec2(.95 * k, 0.);
  vec3 c = texture(art, vec2((face + uv.x) / 3., uv.y)).rgb;
  float l = dot(c, vec3(.3, .55, .15)), r = sat((c.r - max(c.g, c.b) * 1.35) * 4.);
  l = smoothstep(.06, .78, l + r * .16);
  return vec2(l * k * 1.05, r);
}

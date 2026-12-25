// TurkeyShowdown : la vraie carte « Ferme » du jeu, survolée, avec tirs et réticule.
vec2 sol(vec3 x) { return vec2(x.x / 6.2 + .5, x.z / 6.2 + .5); }
float haut(vec2 g) {
  vec3 c = texture(art, g).rgb;
  return 0.;
}
vec2 map(vec3 p) { return vec2(p.y, 0.); }
vec2 rendu(vec2 p) {
  float a = .25 * sin(u * TAU);
  vec3 ta = vec3(.35 * sin(u * TAU), 0, -.35 + .25 * cos(u * TAU));
  vec3 ro = ta + vec3(sin(a) * 3.2, 3.9, -cos(a) * 3.2);
  vec2 q = p - vec2(.6, 0.);
  vec3 rd = regard(ro, ta) * normalize(vec3(q, 2.3));
  float t = -ro.y / rd.y;
  if (t < 0.) return vec2(0.);
  vec3 x = ro + rd * t;
  vec2 g = sol(x), b = abs(g - .5);
  vec2 c = vec2(0.);
  if (max(b.x, b.y) < .5) {
    vec3 m = textureLod(art, g, .5).rgb;
    float l = dot(m, vec3(.35, .55, .1)), r = sat((m.r - m.g * 1.45) * 3.5);
    c = vec2(smoothstep(.1, .72, l) * .95, r);
    c.x *= mix(1., .25, smoothstep(.36, .5, max(b.x, b.y)));
  }
  // Tirs croisés : traits d'un pixel qui filent d'un camp à l'autre.
  mat3 M = transpose(regard(ro, ta));
  for (float i = 0.; i < 9.; i++) {
    float f = fract(u * 4. + i / 9. + h11(i)), s = mod(i, 2.) * 2. - 1.;
    vec3 A = vec3(-1.7 * s + h11(i) * .5, .14, -1. + 1.9 * h11(i + 3.)), B2 = vec3(1.6 * s, .14, -1. + 1.9 * h11(i + 8.));
    vec3 w0 = M * (mix(A, B2, f) - ro), w1 = M * (mix(A, B2, min(f + .09, 1.)) - ro);
    vec2 p0 = w0.xy / w0.z * 2.3, p1 = w1.xy / w1.z * 2.3, e = p1 - p0, z = q - p0;
    float dd = length(z - e * sat(dot(z, e) / dot(e, e)));
    if (dd < 1.1 / R.y) c = vec2(i < 5. ? .7 : 1., i < 5. ? 1. : 0.);
  }
  // Réticule qui change de cible quatre fois par boucle.
  float k = floor(u * 4.), z = smoothstep(0., .35, fract(u * 4.));
  vec2 v0 = vec2(h11(k + 4.) * 1.5 - .5, h11(k + 9.) * .9 - .45), v1 = vec2(h11(mod(k + 1., 4.) + 4.) * 1.5 - .5, h11(mod(k + 1., 4.) + 9.) * .9 - .45);
  vec2 v = floor((q - mix(v0, v1, z)) * R.y * .5);
  float rr = length(v + .5), rm = 9. + 3. * exp(-8. * abs(fract(u * 4.) - .45));
  if (abs(rr - rm) < .75) c = vec2(1., 0.);
  if (min(abs(v.x + .5), abs(v.y + .5)) < .6 && rr > rm - 3. && rr < rm + 4.) c = vec2(1., 0.);
  if (rr < 1.) c = vec2(.7, 1.);
  c.x *= mix(.3, 1., smoothstep(-3.3, -.9, p.x + max(p.y, -.4) * .6));
  return c;
}

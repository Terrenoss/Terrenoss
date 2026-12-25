// Mimic Reborn : la sélection des champions s'affiche en même temps sur le PC et sur le téléphone.
float choisi() { return floor(u * 6.); }
vec2 grille(vec2 q, vec2 n, float e) {
  vec2 g = q * n, c = floor(g), f = abs(fract(g) - .5);
  if (q.x < 0. || q.y < 0. || q.x > 1. || q.y > 1.) return vec2(.04, 0.);
  float k = mod(c.x + c.y * n.x, 15.), s = mod(choisi() * 4. + 1., 15.);
  if (max(f.x, f.y) > .5 - e) return vec2(k == s ? 1. : .03, 1.);
  float t = .2 + .5 * h11(k * 3.3) + .28 * step(length(fract(g) - vec2(.5, .42)), .24);
  return k == s ? vec2(.72, 1.) : vec2(t * .62, 0.);
}
vec3 local(vec3 p, int i) {
  if (i == 0) { p -= vec3(-.15, 1.18, .9); p.xz *= rot(-.22); return p; }
  p -= vec3(2.75, 1.1 + .06 * sin(u * TAU), -.5); p.xz *= rot(.38 + .1 * sin(u * TAU)); p.xy *= rot(-.1);
  return p;
}
vec3 paquet(float i) {
  float t = fract(u * 2. + i / 7.);
  if (mod(i, 2.) > .5) t = 1. - t;
  return mix(vec3(.95, 1.25, .5), vec3(2.3, 1.15, -.4), t) + vec3(0, sin(t * PI) * .55 * (mod(i, 2.) > .5 ? 1. : -.55), 0);
}
const float FX = 1.72, FZ = 2.4;
vec2 map(vec3 p) {
  vec3 mo = moellons(p.xy, vec2(.8, .4));
  float mur = FZ - p.z - .04 * smoothstep(0., .045, mo.x) - .05 * h21(mo.yz);
  vec2 b = p.xy - vec2(FX, .75);
  float baie = max(ogive(b, .62, .95), -b.y);
  mur = max(mur, -max(baie, p.z - 9.));
  float cadre = max(max(abs(baie) - .08, abs(p.z - FZ) - .13), -b.y - .1);
  cadre = min(cadre, max(min(abs(b.x), abs(b.y - .85)) - .03, max(baie, abs(p.z - FZ - .05) - .04)));
  vec2 d = vec2(p.y + .015 * smoothstep(.03, 0., abs(fract(p.z / .55) - .5) * .55), 1.);
  d = pose(d, vec2(min(mur, cadre) * .85, 6.));
  vec3 q = local(p, 0);
  d = pose(d, vec2(boite(q, vec3(1.42, .84, .05), .04), 2.));
  d = pose(d, vec2(min(boite(q - vec3(0, -.95, .1), vec3(.12, .25, .04), .02), boite(q - vec3(0, -1.15, .05), vec3(.5, .03, .28), .02)), 5.));
  d = pose(d, vec2(boite(local(p, 1), vec3(.47, .95, .05), .045), 3.));
  for (float i = 0.; i < 7.; i++) d = pose(d, vec2(length(p - paquet(i)) - .045, 4.));
  return d;
}
vec2 rendu(vec2 p) {
  vec3 ro = vec3(.7, 1.6, -7.6), ta = vec3(1.05, 1.06, 0);
  vec3 rd = regard(ro, ta) * normalize(vec3(p - vec2(.98, 0.), 5.3));
  vec2 h = marche(ro, rd, 20.);
  float vig = mix(.05, 1., smoothstep(-1.5, -.2, p.x));
  if (h.x < 0. || h.x > 12.5) { // la nuit derrière la fenêtre : croissant et étoiles
    vec2 q = rd.xy / rd.z - vec2(.128, .046);
    float r = length(q), lune = step(r, .032) * step(.031, length(q - vec2(.013, .008)));
    float et = step(.985, h21(floor(rd.xy / rd.z * 300.))) * (.4 + .3 * sin(u * TAU + 40. * rd.x));
    return vec2(max(max(lune, .52 * exp(-r * 9.)), et), 0.);
  }
  vec3 x = ro + rd * h.x, n = normale(x), L = normalize(vec3(-.5, .8, -.4));
  float k = max(dot(n, L), 0.) * ombre(x + n * .01, L, 6., 12.), ao = creux(x, n);
  vec3 e1 = vec3(-.15, 1.18, .55) - x, e2 = vec3(2.75, 1.1, -.75) - x;
  float ecran = 1. / (1. + 1.1 * dot(e1, e1)) + .5 / (1. + 1.4 * dot(e2, e2));
  if (h.y > 5.5) return vec2((.05 + .38 * k + .36 * ecran * vacille(1.)) * ao * (.7 + .4 * h21(moellons(x.xy, vec2(.8, .4)).yz)) * vig, 0.);
  if (h.y < 1.5) {
    float e = exp(-2.2 * length(x.xz - vec2(-.1, .2))) + exp(-2.6 * length(x.xz - vec2(2.6, -.9)));
    return vec2((.04 + .26 * k + .32 * e) * ao * (.8 + .3 * h11(floor(x.z / .55 + .5))) * vig, 0.);
  }
  if (h.y > 3.5 && h.y < 4.5) return vec2(.7, 1.);
  int i = h.y < 2.5 ? 0 : 1;
  if (h.y < 3.5) {
    vec3 q = local(x, i);
    vec2 b = i == 0 ? vec2(1.36, .78) : vec2(.42, .84);
    if (q.z < -.03 && all(lessThan(abs(q.xy), b))) {
      vec2 g = q.xy / b * .5 + .5; g.y = 1. - g.y;
      return i == 0 ? grille((g - vec2(.06, .1)) / vec2(.88, .8), vec2(5, 3), .07) : grille((g - vec2(.06, .08)) / vec2(.88, .84), vec2(3, 5), .08);
    }
  }
  return vec2(.1 + .7 * k * ao + .6 * pow(1. + dot(rd, n), 3.), 0.);
}

#version 440
layout(location = 0) in vec4 qt_Vertex;
layout(location = 1) in vec2 qt_MultiTexCoord0;
layout(location = 0) out vec2 offset;
layout(location = 1) out vec4 tint;
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  vec4 c0, c1, c2, c3, c4, c5, c6;
  vec2 view;
  float clock, first;
};
layout(binding = 1) uniform sampler2D letters;

const float TAU = 6.2831853;
const float TURN = TAU / 240.;

// Cuánto está formada la palabra: ciclo de 20 s; cada partícula llega y se va
// con su propio retraso, de izquierda a derecha.
float gather(float t, float late) {
  float c = mod(t, 20.);
  return smoothstep(3.2, 6.8, c - late) * (1. - smoothstep(13., 16.6, c - late));
}

// En una pantalla estrecha o vertical, las figuras se encogen para caber a lo ancho.
float fit() { return min(1., view.x / view.y / 1.5); }

vec2 turn(vec2 p, float a) {
  float s = sin(a), c = cos(a);
  return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

vec3 ball(vec4 r) {
  float z = r.y * 2. - 1., a = TAU * r.x;
  return vec3(sqrt(1. - z * z) * vec2(cos(a), sin(a)), z).xzy;
}

// Las veinticuatro figuras, una por ciclo. La altura de la pantalla mide 1; la z va
// hacia dentro. Todo giro da vueltas enteras cada 240 s.
vec3 figure(float which, float t, vec4 r, vec2 pixel) {
  float a = TAU * r.x, s = t * TURN, half_wide = .5 * view.x / view.y / fit();
  vec3 p;
  if (which < .5) {            // Remolino
    a += s * (6. + floor(r.z * 9.));
    float d = .1 + .95 * sqrt(r.y);
    return vec3(cos(a) * d * half_wide, sin(a) * d * .42 + .07 * sin(a * 3. + s * 24.), 0.);
  } else if (which < 1.5) {    // Saturno
    if (r.w < .5) {
      p = ball(r) * .25;
      p.xz = turn(p.xz, s * 16.);
    } else {
      float d = .34 + .25 * r.y + .035 * step(.55, r.y);
      a += s * (r.y < .55 ? 24. : 16.);
      p = vec3(cos(a) * d, .004 * (r.z - .5), sin(a) * d);
    }
    p.yz = turn(p.yz, -.38);
    p.xy = turn(p.xy, .3);
  } else if (which < 2.5) {    // Doble hélice
    float x = r.x * 2. - 1., side = r.y < .5 ? 0. : .5 * TAU, w = .2;
    if (r.w > .72) {
      x = (floor(r.x * 44.) + .5) / 22. - 1.;
      w *= r.z * 2. - 1.;
      side = 0.;
    }
    a = x * 8. + s * 36. + side;
    p = vec3(x * half_wide * .95, cos(a) * w, sin(a) * w) + (ball(r.zxyw) * .012);
    p.xy = turn(p.xy, .16);
  } else if (which < 3.5) {    // Nudo
    float d = .31 + .13 * cos(3. * a);
    p = vec3(cos(2. * a) * d, sin(2. * a) * d, .13 * sin(3. * a)) + ball(r.yzwx) * .034;
    p.xz = turn(p.xz, s * 20.);
    p.yz = turn(p.yz, .5);
  } else if (which < 4.5) {    // Mar
    // Se ve desde arriba: lo lejano sube hacia el horizonte y se apaga.
    float far = 1. / mix(1., .16, r.y), x = (r.x * 2. - 1.) * half_wide * 1.15 * far, z = far * 1.3;
    float y = .1 * sin(x * 2.2 + z + s * 48.) + .08 * sin(z * 3.2 + s * 72. - x) + .03 * sin(x * 7. - s * 96.);
    return vec3(x / far, -.24 + (.98 + y) / far, .04 * far - .1);
  } else if (which < 5.5) {    // Galaxia espiral
    float d = r.y * r.y * .75 + .02;
    float arm = floor(r.w * 3.) / 3. * TAU;
    a = arm - 5.5 * sqrt(d) + (r.x + r.z - 1.) * .75 + s * 20.;
    p = vec3(cos(a) * d, (r.z - .5) * .16 * exp(-d * 6.), sin(a) * d);
    p.yz = turn(p.yz, -.75);
    p.xy = turn(p.xy, -.2);
  } else if (which < 6.5) {    // Corazón que late
    float h = sin(a);
    p = vec3(16. * h * h * h, -(13. * cos(a) - 5. * cos(2. * a) - 2. * cos(3. * a) - cos(4. * a)) - 2., 0.) * .024;
    float in_ = pow(r.y, .3);
    p *= in_;
    p.z = (r.z < .5 ? -1. : 1.) * .15 * sqrt(1. - in_ * in_);
    p *= 1. + .07 * pow(.5 + .5 * sin(s * 240.), 4.);
    p.xz = turn(p.xz, .55 * sin(s * 24.));
  } else if (which < 7.5) {    // Rosquilla
    float b = TAU * r.y + s * 36.;
    p = vec3(vec2(cos(a), sin(a)) * (.33 + .13 * cos(b)), .13 * sin(b)).xzy;
    p.yz = turn(p.yz, -.6 + .35 * sin(s * 12.));
    p.xy = turn(p.xy, s * 6.);
  } else if (which < 8.5) {    // Infinito
    a += s * 18.;
    float d = 1. + sin(a) * sin(a);
    vec2 ribbon = turn(vec2((r.y - .5) * .17, (r.z - .5) * .02), a + s * 12.);
    p = vec3(.72 * cos(a) / d, .72 * sin(a) * cos(a) / d + ribbon.x, .16 * sin(a) + ribbon.y);
  } else if (which < 9.5) {    // Cubo dentro de cubo
    float face = floor(r.w * 3.), size = r.z < .7 ? .225 : .1;
    float u = r.x * 2. - 1., e = floor(r.y * 4.);
    vec2 edge = vec2(mod(e, 2.) * 2. - 1., floor(e / 2.) * 2. - 1.) + (fract(vec2(r.y * 97., r.z * 89.)) - .5) * .07;
    p = (face < .5 ? vec3(u, edge) : face < 1.5 ? vec3(edge.x, u, edge.y) : vec3(edge, u)) * size;
    float way = r.z < .7 ? 1. : -1.;
    p.xz = turn(p.xz, way * s * 18.);
    p.yz = turn(p.yz, .5 + way * s * 12.);
  } else if (which < 10.5) {   // Tornado
    float y = fract(r.y + s * 10. / TAU), d = .03 + .42 * y * y + .05 * r.z;
    a += s * (30. + floor(r.w * 24.));
    p = vec3(cos(a) * d + .07 * sin(y * 5. + s * 30.), .38 - y * .76, sin(a) * d);
    p.yz = turn(p.yz, -.15);
  } else if (which < 11.5) {   // Flor
    float d = sqrt(r.y), petal = pow(abs(cos(a * 2.5)), .6);
    float open = .8 + .2 * sin(s * 36.);
    p = vec3(vec2(cos(a), sin(a)) * d * (.1 + .4 * petal) * open, -.2 * d * d + .1 * petal * d);
    p.xy = turn(p.xy, s * 8.);
    p.yz = turn(p.yz, .55);
  } else if (which < 12.5) {   // Átomo
    float k = floor(r.z * 3.), fine = fract(r.w * 37.);
    if (r.w < .22) {
      vec3 lump = ball(vec4(fract(floor(r.x * 9.) * .618), fract(floor(r.x * 9.) * .377 + .1), 0., 0.));
      p = lump * .055 + ball(fract(r.yzwx * 7.)) * .04;
      p.xz = turn(p.xz, s * 30.);
    } else {
      float e = s * (60. + k * 12.) + k * 2.;
      a = fine < .3 ? e : a;
      p = vec3(cos(a) * .43, sin(a) * .1, sin(a) * .42) + ball(fract(r.yxwz * 5.)) * (fine < .3 ? .032 : .005);
      p.xy = turn(p.xy, k * TAU / 6. + .5);
    }
    p.xy = turn(p.xy, .2 * sin(s * 12.));
  } else if (which < 13.5) {   // Mariposa
    float beat = .35 + .75 * sin(s * 150.), low = step(.6, r.w), rim = fract(r.w * 41.) < .35 ? 1. : sqrt(r.y);
    // Dos alas por lado, la de arriba mayor, con el borde marcado.
    vec2 wing = vec2(cos(a), sin(a)) * rim * mix(vec2(.24, .15), vec2(.16, .125), low);
    wing.x *= 1. + .25 * wing.y * -6. * (1. - low);
    wing = turn(wing, mix(-.6, .75, low)) + mix(vec2(.225, -.15), vec2(.15, .13), low);
    wing.x = max(wing.x, .004) * (r.z < .5 ? -1. : 1.);
    if (r.w < .07) wing = vec2((r.x - .5) * .024, (r.y - .5) * .4);
    else if (r.w < .1) wing = vec2((.015 + .07 * r.y * r.y) * (r.z < .5 ? -1. : 1.), -.2 - .15 * r.y);
    p = vec3(wing.x * cos(beat), wing.y + .03 + .025 * sin(s * 150. + 2.), -abs(wing.x) * sin(beat));
    p.yz = turn(p.yz, -.45);
    p.xy = turn(p.xy, .22 + .12 * sin(s * 18.));
    p.x += .12 * sin(s * 24.);
    p *= .88;
  } else if (which < 14.5) {   // Reloj de arena
    float run = smoothstep(.25, .8, mod(t + 9., 20.) / 20.);
    if (r.w < .3) {
      float y = r.y * 2. - 1.;
      p = vec3(cos(a), 0., sin(a)) * (.022 + .25 * pow(abs(y), .8));
      p.y = y * .38;
    } else if (r.w < .42) {
      p = vec3(cos(a), 0., sin(a)) * .3 * sqrt(r.y);
      p.y = (r.z < .5 ? -1. : 1.) * (.385 + .025 * fract(r.z * 53.));
    } else {
      // Cada grano cae a su hora: del cono de arriba al montón de abajo.
      float fall = clamp((run * 1.06 - r.y) / .06, 0., 1.), deep = pow(r.z, .333), wide = sqrt(fract(r.w * 71.));
      float up = deep * .3 * pow(max(1. - run, .0001), .333), low = (1. - deep) * .27 * pow(max(run, .0001), .333);
      vec2 high = vec2((.01 + .62 * up) * wide, -.015 - up), heap = vec2(.225 * deep * wide * pow(max(run, .0001), .2), .37 - low);
      vec2 grain = vec2(mix(high.x, heap.x, smoothstep(.75, 1., fall)) * mix(1., .04, smoothstep(0., .2, fall) * (1. - smoothstep(.8, 1., fall))), mix(high.y, heap.y, fall * fall));
      p = vec3(cos(a) * grain.x, grain.y, sin(a) * grain.x);
    }
    p.xz = turn(p.xz, s * 12.);
    p.yz = turn(p.yz, -.2);
    p *= .87;
  } else if (which < 15.5) {   // Fuegos artificiales
    float k = floor(r.w * 7.), raw = t * .3 + k / 7., n = mod(floor(raw), 144.) + k * 17., age = fract(raw);
    vec2 center = (fract(sin(vec2(n * 12.9898, n * 78.233)) * 437.585) - .5) * vec2(1.3 * half_wide, .5) - vec2(0., .08);
    // Cada cohete abre 46 varillas, y cada una arrastra su estela.
    float rod = floor(r.x * 46.), back = max(age - .16 * r.z * r.z, 0.);
    float d = (.24 + .12 * fract(n * .37)) * (1. - exp(-4.5 * back));
    p = ball(vec4(fract(rod * .618), (rod + .5) / 46., 0., 0.)) * d + ball(r.yzwx) * .004;
    p.y += .16 * back * back;
    p.z = age * age * .5 - .1;
    return vec3(p.xy + center, p.z);
  } else if (which < 16.5) {   // Medusa
    float pump = sin(s * 90.), swell = 1. + .1 * pump;
    if (r.w < .6) {
      float b = pow(r.y, .6) * 1.75;
      p = vec3(cos(a) * sin(b) * .27 * swell, -cos(b) * .25 / swell - .1, sin(a) * sin(b) * .27 * swell);
      p.y += .015 * cos(a * 12.) * smoothstep(1.2, 1.75, b);
    } else {
      float inner = step(.88, r.w), k = floor(r.x * 16.) / 16. * TAU, y = r.y;
      float d = mix(.24 * swell * (1. - .35 * y), .06 + .04 * r.z, inner);
      p = vec3(cos(k) * d, -.05 + y * mix(.5, .34, inner), sin(k) * d) + ball(r.zwxy) * mix(.004, .012, inner);
      p.x += .05 * y * sin(y * 9. - s * 90. + k);
      p.z += .05 * y * cos(y * 8. - s * 90. + k * 2.);
    }
    p.y += .03 * sin(s * 90. - 1.2) - .04;
    p.xz = turn(p.xz, s * 10.);
    p.xy = turn(p.xy, .22 * sin(s * 15.));
    p.yz = turn(p.yz, -.2);
  } else if (which < 17.5) {   // Cinta de Möbius
    float v = (r.y - .5) * .3;
    if (r.w < .2) v = r.y < .5 ? -.15 : .15;
    float d = .38 + v * cos(a * .5);
    p = vec3(cos(a) * d, v * sin(a * .5), sin(a) * d);
    p.xz = turn(p.xz, s * 18.);
    p.yz = turn(p.yz, -.75 + .3 * sin(s * 12.));
  } else if (which < 18.5) {   // Árbol de Navidad
    if (r.w < .72) {
      float u = sqrt(r.y) * 3.999, tier = floor(u), f = fract(u);
      float d = .015 + .05 * tier + f * (.1 + .025 * tier);
      p = vec3(cos(a) * d, -.36 + (tier + f * 1.25) * .16, sin(a) * d);
    } else if (r.w < .78) {
      p = vec3(cos(a) * .035, .3 + .12 * r.y, sin(a) * .035);
    } else if (r.w < .95) {
      float u = sqrt(r.y);
      a = u * TAU * 5.;
      p = vec3(cos(a) * (.03 + .27 * u), -.34 + .64 * u, sin(a) * (.03 + .27 * u)) + ball(fract(r.zxyw * 3.)) * .008;
    } else {
      float m = abs(fract(a / TAU * 5.) - .5) * 2.;
      p = vec3(vec2(sin(a), -cos(a)) * mix(.022, .062, m * m) * sqrt(r.y) - vec2(0., .4), 0.);
      return p + vec3(0., .02, -.12);
    }
    p.xz = turn(p.xz, s * 18.);
    p.yz = turn(p.yz, -.15);
  } else if (which < 19.5) {   // Estrella
    float half_point = TAU / 10., th = abs(mod(a + half_point, 2. * half_point) - half_point);
    float edge = .45 * .19 * sin(half_point) / (.45 * sin(th) + .19 * sin(half_point - th)), in_ = sqrt(r.y);
    p = vec3(vec2(sin(a), -cos(a)) * edge * in_, (r.z < .5 ? -1. : 1.) * .12 * (1. - in_));
    p.xz = turn(p.xz, s * 18.);
    p.xy = turn(p.xy, .15 * sin(s * 20.));
  } else if (which < 20.5) {   // Globo terráqueo
    float lat = asin(r.y * 2. - 1.), lon = a;
    if (r.w < .5) lon = floor(r.x * 16.) / 16. * TAU;
    else lat = (floor(r.y * 9.) - 4.) * TAU / 20.;
    p = vec3(cos(lat) * cos(lon), sin(lat), cos(lat) * sin(lon)) * .38 + ball(fract(r.zwyx * 9.)) * .004;
    p.xz = turn(p.xz, s * 20.);
    p.xy = turn(p.xy, .4);
    p.yz = turn(p.yz, -.3);
  } else if (which < 21.5) {   // Marcianito
    p = vec3((pixel - .5) * vec2(.72, .655), (r.z - .5) * .09);
    p.xz = turn(p.xz, .6 * sin(s * 30.));
    // Avanza a saltos, como en la máquina.
    p.x += .24 * sin(floor(t * 2.) * .5 * TURN * 30.);
    p.y += .03 * (mod(floor(t * 2.), 2.) - .5);
  } else if (which < 22.5) {   // Taza de café
    if (r.w < .42) {
      float u = r.y;
      p = vec3(cos(a), 0., sin(a)) * (.23 - .07 * pow(u, 3.));
      p.y = u * .36;
    } else if (r.w < .52) {
      float b = TAU * r.y, arc = (r.x - .5) * 3.6;
      p = vec3(.19 + cos(arc) * (.12 + .024 * cos(b)), .16 + sin(arc) * (.12 + .024 * cos(b)), .024 * sin(b));
    } else if (r.w < .62) {
      p = vec3(cos(a), 0., sin(a)) * .215 * sqrt(r.y);
      p.y = .035 + .004 * sin(p.x * 40. + s * 120.);
    } else if (r.w < .72) {
      p = vec3(cos(a), 0., sin(a)) * .34 * sqrt(r.y);
      p.y = .375 - .03 * r.y;
    } else {
      // Tres hilos de vapor que suben y se abren.
      float k = floor(r.x * 3.) - 1., u = fract(r.y - s * 40. / TAU), open = .008 + .035 * u;
      p = vec3(k * .1 + .045 * sin(u * 8. + k * 2. - s * 60.) * u, .0 - u * .5, .25 * u) + ball(r.zwyx) * open;
    }
    p.y += .07;
    if (r.w < .72) p.xz = turn(p.xz, .5 * sin(s * 20.));
    if (r.w < .72) p.yz = turn(p.yz, -.42);
  } else {                     // Cohete
    if (r.w < .5) {
      float u = r.y;
      p = vec3(cos(a), 0., sin(a)) * .115 * sin(min(u * 1.6, 1.) * TAU / 4.) * (1. - .3 * smoothstep(.7, 1., u));
      p.y = -.42 + u * .6;
    } else if (r.w < .68) {
      float k = floor(r.x * 3.) / 3. * TAU, out_ = r.y, y = mix(.02 + out_ * .16, .16 + out_ * .12, r.z);
      p = vec3(cos(k) * (.1 + .14 * out_), y, sin(k) * (.1 + .14 * out_));
    } else {
      float f = fract(r.y + s * 200. / TAU), d = .075 * sqrt(r.z) * (1. - f) * (1. + .8 * f);
      p = vec3(cos(a) * d + .015 * f * sin(f * 14. - s * 240.), .2 + .3 * f, sin(a) * d);
    }
    p.y -= .02;
    p.xz = turn(p.xz, s * 24.);
    p.xy = turn(p.xy, .55 + .06 * sin(s * 24.));
    p.xy += vec2(.008 * sin(s * 480.), .025 * sin(s * 36.));
  }
  // Perspectiva: lo cercano, más grande.
  p.xy *= 1.5 / (1.5 + p.z);
  return p;
}

// La posición, y en z la profundidad.
vec3 place(float t, vec4 r, vec2 home, vec2 pixel, float q) {
  // La figura cambia en el segundo 11 de cada ciclo, con la palabra formada.
  vec4 e = fract(r * vec4(157.31, 211.73, 97.17, 131.93) + r.yzwx);
  vec3 free = figure(floor(mod(t + 9., 480.) / 20.), t, e, pixel);
  free.xy *= fit();
  // En la palabra: tiembla apenas y toda ella se mece, para no marcar la pantalla.
  vec2 word = home + .0012 * vec2(sin(t * TURN * 60. + r.x * TAU), cos(t * TURN * 72. + r.z * TAU));
  word += vec2(.03 * sin(t * TURN * 7.), .05 * sin(t * TURN * 5.) + .008 * sin(home.x * 4. - t * TURN * 48.));
  // El camino entre ambas se curva.
  vec2 p = mix(free.xy, word, q);
  float bend = q * (1. - q) * (1.2 + r.w);
  return vec3(p + bend * vec2(-p.y, p.x), free.z * (1. - q));
}

// Un punto guardado en letras.png: arriba la palabra, abajo el marcianito.
vec2 target(float n) {
  vec3 raw = floor(texture(letters, (vec2(mod(n, 200.), floor(n / 200.)) + .5) / vec2(200., 240.)).rgb * 255. + .5);
  return vec2(raw.r * 16. + floor(raw.g / 16.), mod(raw.g, 16.) * 256. + raw.b) / 4095.;
}

void main() {
  // Cuatro columnas de la malla son un cuadradito, cerrado en ambos extremos.
  float column = floor(qt_MultiTexCoord0.x * 31999. + .5);
  float n = floor(column / 4.), part = column - n * 4.;
  vec2 corner = vec2(part < 1.5 ? -1. : 1., part < .5 || part > 2.5 ? 0. : qt_MultiTexCoord0.y * 2. - 1.);
  n += first;

  vec2 at = target(n), pixel = target(n + 24000.);
  vec4 r = fract(sin(vec4(n) * vec4(.12989, .78233, .37719, .53987) + vec4(1., 2., 3., 4.)) * 43758.5453);

  float aspect = view.x / view.y, wide = min(.8 * aspect, 1.9);
  vec2 home = (at - .5) * vec2(wide, wide / 4.265168539325843);

  float late = at.x * 1.6 + r.w * 1.2;
  float q = gather(clock, late), before = gather(clock - .05, late);
  vec3 now = place(clock, r, home, pixel, q);
  vec2 p = now.xy;
  vec2 trail = p - place(clock - .05, r, home, pixel, before).xy;

  // Un punto que se estira en la dirección en que vuela.
  float size = mix(.0011 + .0022 * r.w * r.w, .0017 + .0011 * r.z, q);
  size *= clamp(1. - 1.1 * now.z, .5, 1.5);
  float speed = length(trail);
  // La que salta de un extremo a otro no deja rastro.
  speed *= step(speed, .25);
  vec2 along = speed > .0001 ? trail / speed : vec2(1., 0.);
  vec2 stretch = vec2(size + min(speed * .5, .03), size);
  stretch *= max(fit(), .45);
  offset = corner;
  p += along * corner.x * stretch.x + vec2(-along.y, along.x) * corner.y * stretch.y;

  // Los siete tonos del acento recorren la figura y la palabra de lado a lado.
  float h = mix(clamp(now.x / 1.25 + .5 + (r.z - .5) * .12, 0., 1.), at.x, q) * 6.;
  vec4 c = mix(c0, c1, clamp(h, 0., 1.));
  c = mix(c, c2, clamp(h - 1., 0., 1.));
  c = mix(c, c3, clamp(h - 2., 0., 1.));
  c = mix(c, c4, clamp(h - 3., 0., 1.));
  c = mix(c, c5, clamp(h - 4., 0., 1.));
  c = mix(c, c6, clamp(h - 5., 0., 1.));
  float shine = .74 + .26 * sin(clock * TURN * (80. + floor(r.x * 60.)) + r.y * TAU);
  tint = c * mix(.35 + .65 * r.w, shine, q) * mix(1., .55, smoothstep(.004, .04, speed)) * clamp(.85 - 1.3 * now.z * (1. - q), .3, 1.);

  gl_Position = qt_Matrix * vec4(p * view.y + .5 * view, 0., 1.);
}

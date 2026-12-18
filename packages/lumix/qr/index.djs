// lumix/qr 0.2.0: life of a QR code. The code is the compiler's <qr action= value= option=> (baked into rects at compile
// time, docs 08 section 7b). option.anim / frame chase / anim.onscan: the compiler adds a scene script on this package
// that recolours the code's parts (#<id>_f0..f2 finders, _d0.._d3 bands of rows, _fr0.._fr7 frame) every frame:
// qr_k (anim styles, with a still time each cycle), qr_run (a running frame), qr_hit (answer to a scan), qr_col.
// The 0.1.0 helpers stay for scenes that draw around a code on a canvas placed behind it (qr_frame, qr_chase, qr_burst)
// and for elements over it (qr_alpha, qr_scan_y). States: idle, scanned (qr_scanned(): command "qr_scan" today).

/** States. */
export enum Qs { idle, scanned }

let st = 0;            // 0 idle, 1 scanned
let tt = 0;            // ms since start (wraps at 2^30)
let ts = 0;            // ms since the scan
let hold = 4000;       // ms the scanned state lasts
let nsc = 0;           // scans counted

/** Ms the scanned state lasts before idle again (default 4000). */
export function qr_hold(ms: int) { hold = clamp(ms, 500, 60000); }
/** The code was scanned: burst, flash, then idle after qr_hold ms. */
export function qr_scanned() { st = 1; ts = 0; nsc++; }
/** Back to idle now. */
export function qr_reset() { st = 0; ts = 0; }
/** Advances the animation. Call from update(dt). */
export function qr_tick(dt: time) {
  let d = clamp(int(dt), 0, 1000);
  tt = (tt + d) & 0x3FFFFFFF;
  if (st == 1) {
    ts += d;
    if (ts >= hold) { st = 0; ts = 0; }
  }
}
/** State now (int of Qs), scans counted, ms in the scanned state. */
export function qr_state(): int { return st; }
export function qr_count(): int { return nsc; }
export function qr_ms(): int { return st == 1 ? ts : 0; }
/** True for the frame the scanned state began. */
export function qr_just(): bool { return st == 1 && ts == 0; }

// 0..n..0 triangle wave of period p ms
function tri(p: int, n: int): int {
  let k = tt % p;
  return k < p / 2 ? k * n * 2 / p : (p - k) * n * 2 / p;
}

/** Alpha 60..255 of a label that pulses every 1.6 s ("QUÉT MÃ"): #label.alpha = qr_alpha(). Solid while scanned. */
export function qr_alpha(): int { return st == 1 ? 255 : 60 + tri(1600, 195); }

/** Row 0..h-1 of a scan line sweeping down over a code h px tall every 2 s: #line.y = top + qr_scan_y(h). */
export function qr_scan_y(h: int): int { return muldiv(tt % 2000, max(1, h), 2000); }

/**
 * Corner brackets around the square code at x, y (size s), gap px away plus a 0..2 px breath; arm length s / 4,
 * 2 px thick. Colour c, or c2 blinking while scanned. Call from draw() (8 fills).
 */
export function qr_frame(x: int, y: int, s: int, gap: int, c: color, c2: color) {
  let g = gap + (st == 1 ? 0 : tri(1200, 2));
  let a = max(3, s / 4);
  let x0 = x - g - 2;
  let y0 = y - g - 2;
  let x1 = x + s + g;
  let y1 = y + s + g;
  let fl = st == 1 && ts / 150 % 2 == 0;
  fill(x0, y0, a, 2, fl ? c2 : c);
  fill(x0, y0, 2, a, fl ? c2 : c);
  fill(x1 + 2 - a, y0, a, 2, fl ? c2 : c);
  fill(x1, y0, 2, a, fl ? c2 : c);
  fill(x0, y1, a, 2, fl ? c2 : c);
  fill(x0, y1 + 2 - a, 2, a, fl ? c2 : c);
  fill(x1 + 2 - a, y1, a, 2, fl ? c2 : c);
  fill(x1, y1 + 2 - a, 2, a, fl ? c2 : c);
}

// point k of the perimeter (length 4 * m) of the square at x, y size m: x in the low 16 bits, y in the high
function perim(x: int, y: int, m: int, k0: int): int {
  let k = k0 % (4 * m);
  if (k < m) { return (y << 16) + x + k; }
  if (k < 2 * m) { return ((y + k - m) << 16) + x + m; }
  if (k < 3 * m) { return ((y + m) << 16) + x + m - (k - 2 * m); }
  return ((y + m - (k - 3 * m)) << 16) + x;
}

/** n lights (1..8) chasing round the code at x, y size s, gap px out, one lap every 3 s; 2 x 2 dots in c. */
export function qr_chase(x: int, y: int, s: int, gap: int, n: int, c: color) {
  let m = s + 2 * gap + 1;
  let x0 = x - gap - 1;
  let y0 = y - gap - 1;
  let step = 4 * m / clamp(n, 1, 8);
  let k = muldiv(tt % 3000, 4 * m, 3000);
  let i = clamp(n, 1, 8);
  while (i > 0) {
    let p = perim(x0, y0, m, k);
    fill((p & 65535) - 1, (p >> 16) - 1, 2, 2, c);
    k += step;
    i--;
  }
}

/** While scanned (first 1.5 s): 12 sparks fly out from the code's centre edge at x, y size s; c. */
export function qr_burst(x: int, y: int, s: int, c: color) {
  if (st != 1 || ts >= 1500) { return; }
  let r = s / 2 + 2 + ts * 30 / 1000;
  let cx = x + s / 2;
  let cy = y + s / 2;
  for (i in 0..12) {
    let a = fix(i * 30);
    fill(cx + int(sin(a) * r), cy - int(cos(a) * r), 2, 2, c);
  }
}

// 0..254..0 over q = 0..255
function tri8(q: int): int { return q < 128 ? q * 2 : (255 - q) * 2; }

/** Colour between a (k = 0) and b (k = 255). */
export function qr_col(a: color, b: color, k: int): color { return mix(a, b, fix(clamp(k, 0, 255)) / 255); }

/**
 * Mix 0..255 of part i of n for anim style (1 pulse, 2 chase, 3 wave, 4 sparkle, 5 scan): each cycle is speed ms of
 * effect then still ms at 0 (the code in its own colours, scannable).
 */
export function qr_k(style: int, i: int, n: int, speed: int, still: int): int {
  let p = tt % (speed + still);
  if (p >= speed) { return 0; }
  let q = muldiv(p, 256, speed);
  let m = max(n, 1);
  if (style == 1) { return tri8(q); }
  if (style == 2 || style == 5) { return q * m / 256 == i ? 255 : 0; }
  if (style == 3) {
    let w = 512 / (m + 1);
    let d = q - i * 256 / (m + 1);
    return d < 0 || d >= w ? 0 : tri8(d * 256 / w);
  }
  if (style == 4) { return (clamp(i, 0, 255) * 7919 + clamp(p / 120, 0, 10000) * 104729) % 97 < 24 ? 255 : 0; }
  return 0;
}

/** Mix 0..255 of part i of n of a running frame: one lap every 1.6 s, a bright part and a dim tail. */
export function qr_run(i: int, n: int): int {
  let m = max(n, 1);
  let k = muldiv(tt % 1600, m, 1600);
  return k == i ? 255 : (k + m - 1) % m == i ? 96 : 0;
}

/** Mix 0..255 of part i of n in the first 1.5 s after a scan: mode 1 flash (all blink), 2 burst (a light runs round). */
export function qr_hit(mode: int, i: int, n: int): int {
  if (st != 1 || ts >= 1500) { return 0; }
  if (mode == 1) { return ts / 150 % 2 == 0 ? 255 : 0; }
  return ts * max(n, 1) / 300 % max(n, 1) == i ? 255 : 0;
}

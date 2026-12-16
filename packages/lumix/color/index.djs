// lumix/color 0.1.0: colour helpers on the core color type (int(c) is 0xRRGGBB). Integer only, card-safe (.dpv).
// The core already has mix(c1, c2, fix) and rgb(r, g, b); this adds Q16 blends, gradients, HSV, palettes and the
// panel's bit depth (cards show 4..6 bits per channel: col_bits / col_6bit show what the panel will really light).

/** Theme palettes, 5 colours each (col_pal(p, 0..4)): background, dark, main, accent, light. */
export enum Pal { tet, noel, ocean, sunset, neon, gold, forest, mono }

let PAL: int[40];      // filled on first use (dpvm.py fails on two arrays with initialisers in one script)

function pal_fill() {
  PAL[0] = 0x3a0000; PAL[1] = 0x8b0000; PAL[2] = 0xe01b24; PAL[3] = 0xffcc00; PAL[4] = 0xfff1b8;   // tet: lucky red and gold
  PAL[5] = 0x002b1a; PAL[6] = 0x0b6623; PAL[7] = 0xc8102e; PAL[8] = 0xffd700; PAL[9] = 0xffffff;   // noel
  PAL[10] = 0x001a33; PAL[11] = 0x004c99; PAL[12] = 0x0099cc; PAL[13] = 0x33ffcc; PAL[14] = 0xccf2ff;   // ocean
  PAL[15] = 0x2b0a3d; PAL[16] = 0x7a1f5c; PAL[17] = 0xff4f3d; PAL[18] = 0xff9e2c; PAL[19] = 0xffe29a;   // sunset
  PAL[20] = 0x0d0221; PAL[21] = 0xff00a0; PAL[22] = 0x00f0ff; PAL[23] = 0x7cff00; PAL[24] = 0xffffff;   // neon
  PAL[25] = 0x1a1200; PAL[26] = 0x6b4e00; PAL[27] = 0xc9a227; PAL[28] = 0xffd75e; PAL[29] = 0xfff5d6;   // gold
  PAL[30] = 0x0b1f0e; PAL[31] = 0x1e5128; PAL[32] = 0x4e9f3d; PAL[33] = 0xd8e9a8; PAL[34] = 0xf4f1de;   // forest
  PAL[35] = 0x000000; PAL[36] = 0x404040; PAL[37] = 0x808080; PAL[38] = 0xc0c0c0; PAL[39] = 0xffffff;   // mono
}

let gst: int[32];      // gradient stops, 8 per gradient, 0xRRGGBB
let gn: int[4];        // stops in each gradient
let ngr = 0;

/** Red channel 0..255. */
export function col_r(c: color): int { return (int(c) >> 16) & 255; }
/** Green channel 0..255. */
export function col_g(c: color): int { return (int(c) >> 8) & 255; }
/** Blue channel 0..255. */
export function col_b(c: color): int { return int(c) & 255; }

/** Colour from 0xRRGGBB. */
export function col_hex(v: int): color {
  return rgb((v >> 16) & 255, (v >> 8) & 255, v & 255);
}

/** Colour i (0..4, wraps) of palette p. */
export function col_pal(p: Pal, i: int): color {
  if (PAL[39] == 0) { pal_fill(); }
  let v = PAL[int(p) * 5 + ((i % 5) + 5) % 5];
  return rgb((v >> 16) & 255, (v >> 8) & 255, v & 255);
}

// one channel a -> b at t (Q16), int 0xRRGGBB in and out
function lerp24(a: int, b: int, t: int): int {
  let r0 = (a >> 16) & 255;
  let g0 = (a >> 8) & 255;
  let b0 = a & 255;
  let r = r0 + muldiv(((b >> 16) & 255) - r0, t, 65536);
  let g = g0 + muldiv(((b >> 8) & 255) - g0, t, 65536);
  let bl = b0 + muldiv((b & 255) - b0, t, 65536);
  return (r << 16) | (g << 8) | bl;
}

/** a -> b at t (Q16 0..65536, clamped). */
export function col_lerp(a: color, b: color, t: int): color {
  return col_hex(lerp24(int(a), int(b), clamp(t, 0, 65536)));
}

/** New gradient (up to 4); add 2..8 stops with col_grad_add. Returns its id, -1 when full. */
export function col_grad_new(): int {
  if (ngr >= 4) { return -1; }
  ngr++;
  return ngr - 1;
}

/** Next stop of gradient g (stops are evenly spaced, in the order added). */
export function col_grad_add(g: int, c: color) {
  if (g < 0 || g >= ngr || gn[g] >= 8) { return; }
  gst[g * 8 + gn[g]] = int(c);
  gn[g]++;
}

/** Colour of gradient g at t (Q16 0..65536, clamped): first stop at 0, last at 65536. */
export function col_grad(g: int, t: int): color {
  if (g < 0 || g >= ngr || gn[g] == 0) { return #000000; }
  let n = gn[g];
  if (n == 1) { return col_hex(gst[g * 8]); }
  let p = clamp(t, 0, 65536) * (n - 1);
  let i = min(p >> 16, n - 2);
  let f = p - (i << 16);
  return col_hex(lerp24(gst[g * 8 + i], gst[g * 8 + i + 1], f));
}

/** Gradient g as a loop: the last stop runs back into the first (t wraps every 65536): scrolling rainbows. */
export function col_grad_loop(g: int, t: int): color {
  if (g < 0 || g >= ngr || gn[g] == 0) { return #000000; }
  let n = gn[g];
  let p = (t & 65535) * n;
  let i = p >> 16;
  let f = p & 65535;
  let j = (i + 1) % n;
  return col_hex(lerp24(gst[g * 8 + i], gst[g * 8 + j], f));
}

/** HSV to colour: h in degrees (any int, wraps), s and v 0..255. */
export function col_hsv(h: int, s: int, v: int): color {
  let hh = ((h % 360) + 360) % 360;
  let sv = clamp(s, 0, 255);
  let vv = clamp(v, 0, 255);
  let sec = hh / 60;
  let f = (hh % 60) * 255 / 60;            // 0..255 inside the sector
  let p = vv * (255 - sv) / 255;
  let q = vv * (65025 - sv * f) / 65025;
  let t = vv * (65025 - sv * (255 - f)) / 65025;
  if (sec == 0) { return rgb(vv, t, p); }
  if (sec == 1) { return rgb(q, vv, p); }
  if (sec == 2) { return rgb(p, vv, t); }
  if (sec == 3) { return rgb(p, q, vv); }
  if (sec == 4) { return rgb(t, p, vv); }
  return rgb(vv, p, q);
}

/** Hue 0..359 (0 for greys). */
export function col_hue(c: color): int {
  let r = col_r(c);
  let g = col_g(c);
  let b = col_b(c);
  let mx = max(r, max(g, b));
  let d = mx - min(r, min(g, b));
  if (d == 0) { return 0; }
  let h = 0;
  if (mx == r) { h = 60 * (g - b) / d; }
  else if (mx == g) { h = 120 + 60 * (b - r) / d; }
  else { h = 240 + 60 * (r - g) / d; }
  return (h + 360) % 360;
}

/** Saturation 0..255. */
export function col_sat(c: color): int {
  let mx = max(col_r(c), max(col_g(c), col_b(c)));
  if (mx == 0) { return 0; }
  let mn = min(col_r(c), min(col_g(c), col_b(c)));
  return (mx - mn) * 255 / mx;
}

/** Value (brightest channel) 0..255. */
export function col_val(c: color): int {
  return max(col_r(c), max(col_g(c), col_b(c)));
}

/** Brightness: k = 256 keeps c, 128 half, 0 black (k over 256 brightens, channels stop at 255). */
export function col_scale(c: color, k: int): color {
  let kk = max(0, k);
  return rgb(min(255, col_r(c) * kk >> 8), min(255, col_g(c) * kk >> 8), min(255, col_b(c) * kk >> 8));
}

/** Additive light (a + b per channel, stops at 255): glow, sparkle over a colour. */
export function col_add(a: color, b: color): color {
  return rgb(min(255, col_r(a) + col_r(b)), min(255, col_g(a) + col_g(b)), min(255, col_b(a) + col_b(b)));
}

/** Keep the n high bits of each channel (n 1..8), as a panel of n bits per colour shows it. */
export function col_bits(c: color, n: int): color {
  let m = (0xFF00 >> clamp(n, 1, 8)) & 255;
  return col_hex(int(c) & (m | (m << 8) | (m << 16)));
}

/** What a 6-bit panel shows (the Lumix ceiling): low 2 bits of each channel dropped. */
export function col_6bit(c: color): color {
  return col_hex(int(c) & 0xFCFCFC);
}

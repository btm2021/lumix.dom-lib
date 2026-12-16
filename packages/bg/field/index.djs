// bg/field 0.1.0: helper for the cell-grid backgrounds (bg/plasma, bg/waves, bg/fire, bg/gradient-shift); no effect
// of its own. The canvas is cut into cells; each cell holds one value 0..255 made once by the effect's setup (the
// "pre-made" field). A frame only turns a phase: cell colour = palette[(value + phase) / 16], 16 colours per palette.
// Card rules (script VM, .dpv) this follows: fill() colours are constants (a palette is a tree of constants), drawing
// happens in draw() only and repaints every cell (the card's canvas buffer starts empty at each draw()), and the
// phase is quantised so draw() runs at most 25 times a second.
// Cost on the card: about 2 steps per cell + 1 per 16 px each time the phase moves (192x64, cells 8x4: ~1540 steps,
// at most 25 times a second); nothing between two phase steps.

const MAXN = 768;

/** Palettes (16 colours each, cyclic). */
export enum Pal { neon, ocean, fire, rainbow, gold, sunset }

let NX = 24;
let NY = 16;
let CW = 8;
let CH = 4;
let N = 384;
let v: byte[768];
let acc = 0;             // phase in Q8: 0..0xFFFF is one turn of the palette
let rate = 0;            // phase units (Q8) per ms
let qs = 1;              // phase quantum: a draw() at most every 40 ms
let ph = 0;              // quantised phase 0..255, read by draw()

// colour k (0..15) of palette p (Pal): constants only, so the card can draw them (indexed canvas buffer)
export function field_col(p: int, k: int): color {
  if (p == 0) { return (k < 8 ? (k < 4 ? (k < 2 ? (k < 1 ? #c800a0 : #a000be) : (k < 3 ? #7800dc : #4614e1)) : (k < 6 ? (k < 5 ? #1428e6 : #0a64e1) : (k < 7 ? #00a0dc : #00b9b9))) : (k < 12 ? (k < 10 ? (k < 9 ? #00d296 : #00b9b9) : (k < 11 ? #00a0dc : #0a64e1)) : (k < 14 ? (k < 13 ? #1428e6 : #4614e1) : (k < 15 ? #7800dc : #a000be)))); }
  if (p == 1) { return (k < 8 ? (k < 4 ? (k < 2 ? (k < 1 ? #000828 : #001446) : (k < 3 ? #002064 : #003282)) : (k < 6 ? (k < 5 ? #0050a0 : #006ebe) : (k < 7 ? #2391d6 : #58b7ea))) : (k < 12 ? (k < 10 ? (k < 9 ? #8cdcff : #58b7ea) : (k < 11 ? #2391d6 : #006ebe)) : (k < 14 ? (k < 13 ? #0050a0 : #003282) : (k < 15 ? #002064 : #001446)))); }
  if (p == 2) { return (k < 8 ? (k < 4 ? (k < 2 ? (k < 1 ? #000000 : #000000) : (k < 3 ? #000000 : #000000)) : (k < 6 ? (k < 5 ? #2d0000 : #680400) : (k < 7 ? #ad1700 : #dd3c00))) : (k < 12 ? (k < 10 ? (k < 9 ? #ff6e00 : #ffa619) : (k < 11 ? #ffb21e : #ff7905)) : (k < 14 ? (k < 13 ? #e44600 : #ba1a00) : (k < 15 ? #760800 : #380000)))); }
  if (p == 3) { return (k < 8 ? (k < 4 ? (k < 2 ? (k < 1 ? #ff0000 : #ff4600) : (k < 3 ? #ff8c00 : #eebe00)) : (k < 6 ? (k < 5 ? #d6e700 : #a3ff0f) : (k < 7 ? #4bff32 : #00f95b))) : (k < 12 ? (k < 10 ? (k < 9 ? #00d0a8 : #00a6f4) : (k < 11 ? #1764ff : #311eff)) : (k < 14 ? (k < 13 ? #6400f1 : #aa00d9) : (k < 15 ? #e000af : #f00058)))); }
  if (p == 4) { return (k < 8 ? (k < 4 ? (k < 2 ? (k < 1 ? #281400 : #462700) : (k < 3 ? #643a00 : #895505)) : (k < 6 ? (k < 5 ? #bc8214 : #eeaf23) : (k < 7 ? #ffcb46 : #ffdd73))) : (k < 12 ? (k < 10 ? (k < 9 ? #fff0a0 : #ffdd73) : (k < 11 ? #ffcb46 : #eeaf23)) : (k < 14 ? (k < 13 ? #bc8214 : #895505) : (k < 15 ? #643a00 : #462700)))); }
  return (k < 8 ? (k < 4 ? (k < 2 ? (k < 1 ? #28003c : #4e0044) : (k < 3 ? #73004b : #97054b)) : (k < 6 ? (k < 5 ? #b9143c : #db232d) : (k < 7 ? #ec411e : #f6670f))) : (k < 12 ? (k < 10 ? (k < 9 ? #ff8c00 : #f6670f) : (k < 11 ? #ec411e : #db232d)) : (k < 14 ? (k < 13 ? #b9143c : #97054b) : (k < 15 ? #73004b : #4e0044))));
}

/**
 * Cuts a w x h canvas into cells of cw x ch px (1..64 each; cells are made larger until there are at most 768).
 * Returns the number of cells. Call first, from setup().
 */
export function field_grid(w: int, h: int, cw: int, ch: int): int {
  CW = clamp(cw, 1, 64);
  CH = clamp(ch, 1, 64);
  NX = (max(1, w) + CW - 1) / CW;
  NY = (max(1, h) + CH - 1) / CH;
  while (NX * NY > MAXN) {
    CW = CW * 2;
    NX = (max(1, w) + CW - 1) / CW;
  }
  N = NX * NY;
  return N;
}

/** Columns and rows of the grid; cell size in px (after field_grid). Cell i is column i % cols, row i / cols. */
export function field_cols(): int { return NX; }
export function field_rows(): int { return NY; }
export function field_cw(): int { return CW; }
export function field_ch(): int { return CH; }

/** Column of cell i (0..cols - 1). */
export function field_cx(i: int): int { return i % NX; }

/** Row of cell i. */
export function field_cy(i: int): int { return i / NX; }

/** Centre of cell i in px (x). */
export function field_px(i: int): int { return (i % NX) * CW + CW / 2; }

/** Centre of cell i in px (y). */
export function field_py(i: int): int { return (i / NX) * CH + CH / 2; }

/** Sets the value of cell i (kept modulo 256). */
export function field_set(i: int, val: int) {
  if (i >= 0 && i < N) { v[i] = val & 255; }
}

/** ms for the palette to go round once (500..60000); 0 = still. */
export function field_speed(period: int) {
  if (period <= 0) { rate = 0; return; }
  let p = clamp(period, 500, 60000);
  rate = (256 << 8) / p;
  qs = max(1, (256 * 40 + p - 1) / p);
}

/** Turns the phase by dt (ms); draw() runs again only when the quantised phase moves. */
export function field_step(dt: time) {
  if (rate == 0) { return; }
  acc = (acc + rate * clamp(int(dt), 0, 100)) & 0xFFFF;
  let p = acc >> 8;
  ph = p - p % qs;
}

/**
 * Paints every cell in palette p (Pal); neighbours of one colour in a row are one fill(). Covers the whole canvas.
 * Call from draw().
 */
export function field_paint(p: int) {
  let y = 0;
  let i = 0;
  while (y < NY) {
    let x0 = 0;
    let k0 = ((v[i] + ph) >> 4) & 15;
    let x = 1;
    i++;
    while (x < NX) {
      let k = ((v[i] + ph) >> 4) & 15;
      if (k != k0) {
        fill(x0 * CW, y * CH, (x - x0) * CW, CH, field_col(p, k0));
        x0 = x;
        k0 = k;
      }
      x++;
      i++;
    }
    fill(x0 * CW, y * CH, (NX - x0) * CW, CH, field_col(p, k0));
    y++;
  }
}

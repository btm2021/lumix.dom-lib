// lumix/list 0.1.0: long lists on small panels: pages (every rows items, one page at a time) or a line-by-line
// scroll that loops back to the first item. The package keeps the position; the scene draws the rows:
//   canvas: for (r in 0..ROWS + 1) { let k = list_item(r); if (k >= 0) { text(x, y + list_y(r), <text of item k>, c); } }
//     (make the canvas exactly the list area: rows leaving the top are cut by its edge)
//   elements (page mode): item i placed at row i % rows by CSS, bind-visible="list_on(i)".
// Strings stay in the scene: a function cannot return or take a string on the card (.dpv).

/** page: whole pages; scroll: one row at a time, smooth, looping. */
export enum Mode { page, scroll }

let n = 0;
let rows = 1;
let rh = 8;
let mode: Mode = Mode.page;
let hold = 3000;
let mv = 300;
let top = 0;            // first item shown
let tm = 0;             // ms since the last change
let off = 0;            // px the rows have moved up (scroll)
let paused = false;

/**
 * items: number of items; nrows: rows shown (1..32); row_h: px per row (1..64); m: Mode.page | Mode.scroll;
 * holdms: time per page / per row, move included; movems: scroll movement (0..5000, ignored by page mode).
 */
export function list_setup(items: int, nrows: int, row_h: int, m: Mode, holdms: time, movems: time) {
  n = max(0, items);
  rows = clamp(nrows, 1, 32);
  rh = clamp(row_h, 1, 64);
  mode = m;
  mv = clamp(int(movems), 0, 5000);
  hold = max(int(holdms), mv + 100);
  top = 0;
  tm = 0;
  off = 0;
}

/** Next page / next row now (wraps). */
export function list_next() {
  tm = 0;
  off = 0;
  if (n <= rows) { return; }
  if (mode == Mode.scroll) { top = (top + 1) % n; } else { top = top + rows >= n ? 0 : top + rows; }
}

/** Stops (true) or resumes (false) the automatic paging / scrolling. */
export function list_pause(p: bool) { paused = p; }

/** Advances the clock by dt (ms). Call from update(). A list that fits never moves. */
export function list_step(dt: time) {
  if (paused || n <= rows) { return; }
  tm += clamp(int(dt), 0, 1000);
  if (tm >= hold) {
    list_next();
  } else if (mode == Mode.scroll && mv > 0 && tm > hold - mv) {
    off = rh * (tm - (hold - mv)) / mv;
  }
}

/** Item shown on visible row r (0 = top; in scroll mode row nrows is the one coming in), or -1. */
export function list_item(r: int): int {
  if (r < 0 || n == 0) { return -1; }
  if (n <= rows) { return r < n ? r : -1; }
  if (mode == Mode.scroll) { return r <= rows ? (top + r) % n : -1; }
  return r < rows && top + r < n ? top + r : -1;
}

/** Top of visible row r in px from the top of the list area (scroll: minus the movement). */
export function list_y(r: int): int { return r * rh - off; }

/** Is item i on screen now (for bind-visible in page mode; scroll mode: its row is shown). */
export function list_on(i: int): bool {
  if (i < 0 || i >= n) { return false; }
  if (n <= rows) { return true; }
  if (mode == Mode.page) { return i >= top && i < top + rows; }
  return (i - top + n) % n <= rows;
}

/** Visible row of item i in page mode (i % rows): where the scene places it. */
export function list_row(i: int): int { return i % rows; }

/** Current page, 0-based (page mode; scroll mode: top / rows). */
export function list_page(): int { return top / rows; }

/** Number of pages. */
export function list_pages(): int { return max(1, (n + rows - 1) / rows); }

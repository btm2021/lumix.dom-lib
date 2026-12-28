// lumix/track 0.1.0: standard proof-of-play and interaction events for ads ("track.play", "track.view", "track.scan",
// "track.touch"), sent with emit() at a rate the card accepts (it keeps 8 and refills 4 a second: ADR-0156 section 6).
// Events are counted per kind and content id (0..7) and sent one at a time, at most one per interval, coalesced:
// v = id * 65536 + count (count since the last send of that pair, <= 65535); a view sends id * 65536 + seconds.
// The card shows the last 8 emits at GET /api/v1/rt2 (sys.emit) and in its devlog; a cloud report reads them there.

/** Kinds of event. */
export enum Ev { play, view, scan, touch }

let pend: int[32];     // pending count of (kind * 8 + id)
let np = 0;            // pairs with a pending count
let tot: int[4];       // all-time count per kind
let sent = 0;          // emits made
let gap = 0;           // ms until the next emit may go
let every = 300;       // ms between emits
let cur = 0;           // round-robin position of the sender
let vid = -1;          // id of the view running
let vms = 0;           // its ms so far

/** Interval between emits in ms (default 300 = 3.3 a second; the card refills 4 a second). */
export function trk_interval(ms: int) { every = clamp(ms, 100, 60000); }

function add(k: int, id: int, n: int) {
  if (id < 0 || id > 7) { return; }
  let i = k * 8 + id;
  if (pend[i] == 0) { np++; }
  pend[i] = min(65535, pend[i] + n);
  tot[k] += n;
}

/** Content id (0..7) was played (call at its start: proof of play). */
export function trk_play(id: int) { add(0, id, 1); }
/** QR of content id was scanned (from the cloud's command, or a sys/qr event when it exists). */
export function trk_scan(id: int) { add(2, id, 1); }
/** Content id was touched / a key chose it. */
export function trk_touch(id: int) { add(3, id, 1); }

/** A view of content id begins (ends the running one). The view is sent in whole seconds when it ends. */
export function trk_view_begin(id: int) {
  trk_view_end();
  vid = id >= 0 && id <= 7 ? id : -1;
  vms = 0;
}

/** The running view ends: its seconds are queued (a view under 1 s is not sent). */
export function trk_view_end() {
  if (vid >= 0 && vms >= 1000) {
    let i = 8 + vid;
    if (pend[i] == 0) { np++; }
    pend[i] = min(65535, pend[i] + vms / 1000);
    tot[1] += 1;
  }
  vid = -1;
  vms = 0;
}

// sends pending pair i
function send(i: int) {
  let v = i % 8 * 65536 + pend[i];
  let k = i / 8;
  if (k == 0) { emit("track.play", v); }
  if (k == 1) { emit("track.view", v); }
  if (k == 2) { emit("track.scan", v); }
  if (k == 3) { emit("track.touch", v); }
  pend[i] = 0;
  np--;
  sent++;
}

/** Counts the view and sends at most one pending event. Call from update(dt) (~15 steps, up to ~150 when sending). */
export function trk_tick(dt: time) {
  let d = clamp(int(dt), 0, 1000);
  if (vid >= 0) { vms = min(0x3FFFFFFF, vms + d); }
  gap = max(0, gap - d);
  if (gap > 0 || np == 0) { return; }
  let n = 0;
  while (n < 32) {
    let i = (cur + n) % 32;
    if (pend[i] > 0) {
      send(i);
      cur = (i + 1) % 32;
      gap = every;
      return;
    }
    n++;
  }
}

/** Events of kind k (int of Ev) since the scene started (views: views ended). */
export function trk_count(k: int): int { return k >= 0 && k < 4 ? tot[k] : 0; }
/** Emits made. */
export function trk_sent(): int { return sent; }
/** Pairs waiting to be sent. */
export function trk_pending(): int { return np; }
/** ms of the running view (0 when none). */
export function trk_view_ms(): int { return vid >= 0 ? vms : 0; }

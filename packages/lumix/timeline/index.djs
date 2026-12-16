// lumix/timeline 0.1.0: tweens laid out on a time line, GSAP style, written into numbered channels (0..15) that the
// scene reads (#title.y = tl_val(0);). A package cannot hold element handles or function values on the card (.dpv,
// docs/10 section 13), so: targets are channel numbers, "call" is a cue id the scene polls with tl_poll().
// Build in init(), then tl_play() and tl_step(dt) every frame. Up to 4 timelines, 48 tweens, 16 cues, 16 channels.
//
// Position of the next thing added (one-shot; default: the end of the timeline so far):
//   tl_offset(t, -200ms)  "-=200" (200 ms before the end)     tl_offset(t, 300ms)  "+=300"
//   tl_with(t, 0ms)       "<" (with the start of the last one) tl_at(t, 1500ms)     absolute
//   tl_at_label(t, L, 0ms) at label L (tl_label(t, L) puts label L at the current position)
// A channel shows the value of the latest-starting tween that has started; before any has started, the from value
// of the first one. One channel belongs to one timeline (a nested one counts as its parent's).
import { ease_code, Ease } from "lumix/ease";

const NTL = 4;
const NIT = 48;
const NCU = 16;
const NCH = 16;
const NLB = 8;
const NONE = -1000000000;

let lpar: int[4];      // parent timeline, -1 root
let lpoff: int[4];     // start in the parent
let ldep: int[4];      // nesting depth (root 0)
let lend: int[4];      // length of one pass
let llast: int[4];     // start of the last thing added
let lpend: int[4];     // position for the next thing added, NONE: the end
let lclk: int[4];      // root clock (ms since play, repeats included)
let lrun: int[4];      // root: 0 idle, 1 playing, 2 paused
let lrep: int[4];      // extra passes, -1 forever
let lyo: int[4];       // 1: every other pass backwards
let lt: int[4];        // local time this step (NONE: not active)
let lprev: int[4];     // local time at the previous step (cues fire in (lprev, lt])
let lseek: int[4];     // 1: jumped, no cues this step
let lab: int[32];      // label ms, 8 per timeline
let ntl = 0;
let maxdep = 0;

let itl: int[48];
let ich: int[48];
let ia: int[48];
let ib: int[48];
let ist: int[48];
let idur: int[48];
let ik: int[48];
let nit = 0;

let ctl: int[16];
let cid: int[16];
let cpos: int[16];
let ncu = 0;

let chv: int[16];      // channel values
let chs: int[16];      // start of the tween that wrote it this step
let chf: int[16];      // earliest start among not-yet-started tweens
let nch = 0;

let qid: int[8];       // fired cues, oldest first
let qh = 0;
let qn = 0;

/** New empty timeline, stopped. Returns its id (0..3), -1 when all 4 are taken. */
export function tl_new(): int {
  if (ntl >= NTL) { return -1; }
  let t = ntl;
  ntl++;
  lpar[t] = -1;
  lpend[t] = NONE;
  lrep[t] = 0;
  lt[t] = NONE;
  lprev[t] = -1;
  for (i in 0..8) { lab[t * NLB + i] = 0; }
  return t;
}

function okt(t: int): bool {
  return t >= 0 && t < ntl;
}

// where the next thing goes (the pending position or the end), and the pending position is used up
function place(t: int): int {
  let p = lpend[t] == NONE ? lend[t] : max(0, lpend[t]);
  lpend[t] = NONE;
  llast[t] = p;
  return p;
}

/** Tween channel ch from a to b in ms along k, at the current position. Returns the tween index, -1 when full. */
export function tl_to(t: int, ch: int, a: int, b: int, ms: time, k: Ease): int {
  if (!okt(t) || nit >= NIT || ch < 0 || ch >= NCH) { return -1; }
  let p = place(t);
  let i = nit;
  nit++;
  itl[i] = t;
  ich[i] = ch;
  ia[i] = a;
  ib[i] = b;
  ist[i] = p;
  idur[i] = max(0, int(ms));
  ik[i] = int(k);
  lend[t] = max(lend[t], p + idur[i]);
  nch = max(nch, ch + 1);
  return i;
}

/** Set channel ch to v at the current position (a tween of 0 ms). */
export function tl_set(t: int, ch: int, v: int): int {
  return tl_to(t, ch, v, v, 0ms, Ease.linear);
}

/** Next thing at ms from the start of the timeline. */
export function tl_at(t: int, ms: time) {
  if (okt(t)) { lpend[t] = int(ms); }
}

/** Next thing at the end plus ms: tl_offset(t, -200ms) is GSAP "-=200". */
export function tl_offset(t: int, ms: time) {
  if (okt(t)) { lpend[t] = lend[t] + int(ms); }
}

/** Next thing at the start of the last one plus ms (GSAP "<"). */
export function tl_with(t: int, ms: time) {
  if (okt(t)) { lpend[t] = llast[t] + int(ms); }
}

/** Label id (0..7) at the current position (the pending one, or the end); does not use the position up. */
export function tl_label(t: int, id: int) {
  if (!okt(t) || id < 0 || id >= NLB) { return; }
  lab[t * NLB + id] = lpend[t] == NONE ? lend[t] : lpend[t];
}

/** Next thing at label id plus ms. */
export function tl_at_label(t: int, id: int, ms: time) {
  if (!okt(t) || id < 0 || id >= NLB) { return; }
  lpend[t] = lab[t * NLB + id] + int(ms);
}

/** Nothing for ms at the current position (the timeline gets at least that long). */
export function tl_wait(t: int, ms: time) {
  if (!okt(t)) { return; }
  let p = place(t);
  lend[t] = max(lend[t], p + int(ms));
}

/** Cue id at the current position: tl_poll() returns id once the playhead passes it (GSAP .call()). */
export function tl_cue(t: int, id: int): int {
  if (!okt(t) || ncu >= NCU) { return -1; }
  let p = place(t);
  ctl[ncu] = t;
  cid[ncu] = id;
  cpos[ncu] = p;
  ncu++;
  lend[t] = max(lend[t], p);
  return ncu - 1;
}

/** One pass of t in ms. */
export function tl_len(t: int): int {
  if (!okt(t)) { return 0; }
  return lend[t];
}

/** All passes of t in ms; -1 when it repeats forever. */
export function tl_total(t: int): int {
  if (!okt(t)) { return 0; }
  if (lrep[t] < 0) { return -1; }
  return lend[t] * (lrep[t] + 1);
}

/** Put child (built, not played) inside parent at the current position; it then runs on the parent's clock.
 *  Finish building child (and its repeat/yoyo) before this call: its length is read now. */
export function tl_nest(parent: int, child: int) {
  if (!okt(parent) || !okt(child) || parent == child || lpar[child] >= 0) { return; }
  let p = place(parent);
  let tot = lrep[child] < 0 ? lend[child] : lend[child] * (lrep[child] + 1);
  lpar[child] = parent;
  lpoff[child] = p;
  ldep[child] = ldep[parent] + 1;
  maxdep = max(maxdep, ldep[child]);
  lend[parent] = max(lend[parent], p + tot);
}

/** n more passes after the first (-1: forever). */
export function tl_repeat(t: int, n: int) {
  if (okt(t)) { lrep[t] = max(-1, n); }
}

/** Every other pass backwards. */
export function tl_yoyo(t: int, on: bool) {
  if (okt(t)) { lyo[t] = on ? 1 : 0; }
}

/** Play from where it is (from 0 the first time). Root timelines only. */
export function tl_play(t: int) {
  if (okt(t) && lpar[t] < 0) { lrun[t] = 1; }
}

/** Pause; the channels keep their values. */
export function tl_pause(t: int) {
  if (okt(t) && lpar[t] < 0 && lrun[t] == 1) { lrun[t] = 2; }
}

/** Jump to ms (repeats included); cues between are not fired. Works paused or stopped too. */
export function tl_seek(t: int, ms: time) {
  if (!okt(t) || lpar[t] >= 0) { return; }
  lclk[t] = max(0, int(ms));
  lseek[t] = 1;
  if (lrun[t] == 0) { lrun[t] = 2; }
}

/** From 0 again and play. */
export function tl_restart(t: int) {
  tl_seek(t, 0ms);
  tl_play(t);
}

/** Time of the root clock in ms (repeats included). */
export function tl_time(t: int): int {
  if (!okt(t)) { return 0; }
  return lclk[t];
}

/** True when a finite root timeline has played all its passes. */
export function tl_done(t: int): bool {
  if (!okt(t) || lrep[t] < 0) { return false; }
  return lclk[t] >= lend[t] * (lrep[t] + 1);
}

/** Value of channel ch now. */
export function tl_val(ch: int): int {
  if (ch < 0 || ch >= NCH) { return 0; }
  return chv[ch];
}

/** Next cue id fired since the last call, -1 when none. Holds 8; when more fire, the oldest are dropped. */
export function tl_poll(): int {
  if (qn == 0) { return -1; }
  let v = qid[qh];
  qh = (qh + 1) % 8;
  qn--;
  return v;
}

// raw time inside t's pass sequence -> time inside one pass (repeat, yoyo, held at the ends)
function fold(t: int, raw: int): int {
  let ln = max(1, lend[t]);
  if (raw <= 0) { return 0; }
  let pass = raw / ln;
  if (lrep[t] >= 0 && pass > lrep[t]) { return (lyo[t] == 1 && (lrep[t] & 1) == 1) ? 0 : lend[t]; }
  let p = raw % ln;
  if (lyo[t] == 1 && (pass & 1) == 1) { p = ln - p; }
  return p;
}

function push(id: int) {
  if (qn == 8) { qh = (qh + 1) % 8; qn--; }
  qid[(qh + qn) % 8] = id;
  qn++;
}

/** Advance playing timelines by dt and write the channels. Call once per frame from update(). */
export function tl_step(dt: time) {
  let d = clamp(int(dt), 0, 1000);
  let t = 0;
  let moved = false;
  while (t < ntl) {                                   // root clocks
    t++;
    let r = t - 1;
    if (lseek[r] == 1) { moved = true; }
    if (lpar[r] >= 0 || lrun[r] != 1) { continue; }
    moved = true;
    let c = lclk[r] + d;
    let per = max(1, lend[r]) * (lyo[r] + 1);
    if (lrep[r] < 0 && c >= per * 2) { c = c - per; }            // forever: fold whole periods
    if (lrep[r] >= 0) { c = min(c, lend[r] * (lrep[r] + 1)); }
    lclk[r] = c;
  }
  if (!moved) { return; }                            // nothing plays: channels and cues stay as they are
  let dep = 0;
  while (dep <= maxdep) {                             // local times, parents before children
    t = 0;
    while (t < ntl) {
      t++;
      let u = t - 1;
      if (ldep[u] != dep) { continue; }
      lprev[u] = lt[u];
      let p = lpar[u];
      let raw = NONE;
      if (p < 0 && lrun[u] != 0) { raw = lclk[u]; }
      if (p >= 0 && lt[p] != NONE) { raw = lt[p] - lpoff[u]; }
      lt[u] = raw == NONE ? NONE : fold(u, raw);
      if (p >= 0 && lseek[p] == 1) { lseek[u] = 1; }
    }
    dep++;
  }
  let i = 0;
  while (i < ncu) {                                   // cues
    i++;
    let q = ctl[i - 1];
    let cur = lt[q];
    let was = lprev[q];
    let at = cpos[i - 1];
    if (cur == NONE || lseek[q] == 1 || cur == was) { continue; }
    let fire = false;
    if (was == NONE) { fire = at <= cur; }
    else if (cur > was) { fire = at > was && at <= cur; }                     // forwards
    else if (lyo[q] == 1) { fire = at >= cur && at < was; }                   // backwards (yoyo)
    else { fire = at > was || at <= cur; }                                     // wrapped to the next pass
    if (fire) { push(cid[i - 1]); }
  }
  i = 0;
  while (i < nch) { chs[i] = NONE; chf[i] = 1000000000; i++; }
  i = 0;
  while (i < nit) {                                   // tweens
    i++;
    let n = i - 1;
    let tm = lt[itl[n]];
    if (tm == NONE) { continue; }
    let ch = ich[n];
    let s0 = ist[n];
    if (tm < s0) {
      if (chs[ch] == NONE && s0 < chf[ch]) { chf[ch] = s0; chv[ch] = ia[n]; }
      continue;
    }
    if (s0 < chs[ch]) { continue; }
    chs[ch] = s0;
    let gone = tm - s0;
    if (gone >= idur[n]) { chv[ch] = ib[n]; continue; }
    let e = ease_code(ik[n], muldiv(gone, 65536, idur[n]));
    chv[ch] = ia[n] + muldiv(ib[n] - ia[n], e, 65536);
  }
  t = 0;
  while (t < ntl) { lseek[t] = 0; t++; }
}

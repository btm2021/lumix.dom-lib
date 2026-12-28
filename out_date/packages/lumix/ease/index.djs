// lumix/ease 0.1.0: easing curves on Q16 integers. t and the result are 0..65536 (= 0..1); back and elastic go a
// little outside that range on purpose. Card-safe (.dpv): ints only (Q16 fixed point; 2^-x = shifts and a fitted
// cubic, error under 1e-4), the core sin()/cos() for sine and elastic. No table: no array, nothing to fill.
// Every curve is an "in" curve; out(t) = 1 - in(1 - t) and in-out is two halves of in, so all families share one path.

/** 1.0 in the Q16 scale every function here uses. */
export const EQ = 65536;

/** Curve and mode. int(k): 0 linear, then 3 per family (in, out, inout): quad cubic quart quint sine expo back elastic bounce. */
export enum Ease {
  linear,
  in_quad, out_quad, inout_quad, in_cubic, out_cubic, inout_cubic, in_quart, out_quart, inout_quart,
  in_quint, out_quint, inout_quint, in_sine, out_sine, inout_sine, in_expo, out_expo, inout_expo,
  in_back, out_back, inout_back, in_elastic, out_elastic, inout_elastic, in_bounce, out_bounce, inout_bounce
}


// out / in-out from the "in" value r of x (see ease_code)
function fin(m: int, u: int, r: int): int {
  if (m == 0) { return r; }
  if (m == 1) { return 65536 - r; }
  if (u < 32768) { return r / 2; }
  return 65536 - r / 2;
}

/** Eased progress for a curve given as int(Ease) (what tween/timeline slots store). t is clamped to 0..65536.
 *  Flat on purpose: the board counts nesting through calls (32 levels in all) and callers stack on this. */
export function ease_code(k: int, t: int): int {
  let u = clamp(t, 0, 65536);
  if (k <= 0 || k > 27) { return u; }
  let f = (k - 1) / 3 + 1;                 // 1 quad 2 cubic 3 quart 4 quint 5 sine 6 expo 7 back 8 elastic 9 bounce
  let m = (k - 1) % 3;                     // 0 in, 1 out, 2 inout
  let x = u;                               // input of the "in" curve
  if (m == 1) { x = 65536 - u; }
  if (m == 2) { x = u < 32768 ? u * 2 : (65536 - u) * 2; }
  let r = x;
  if (f <= 4) {                            // x^(f+1)
    let p = f;
    while (p > 0) { r = muldiv(r, x, 65536); p--; }
    return fin(m, u, r);
  }
  if (f == 5) {                            // 1 - cos(90 x)
    let c5 = cos(muldiv(x, 1440, 65536) / 16.0);
    return fin(m, u, 65536 - int(c5 * 16384) * 4);
  }
  if (f == 7) {                            // 2.70158 x^3 - 1.70158 x^2
    let t2 = muldiv(x, x, 65536);
    let t3 = muldiv(t2, x, 65536);
    return fin(m, u, muldiv(t3, 177050, 65536) - muldiv(t2, 111514, 65536));
  }
  if (f == 9) {                            // 1 - out_bounce(1 - x), out_bounce = 7.5625 v^2 + base by pieces
    let y = 65536 - x;
    let v = y;
    let base = 0;
    if (y >= 23831) { v = y - 35747; base = 49152; }
    if (y >= 47663) { v = y - 53620; base = 61440; }
    if (y >= 59578) { v = y - 62557; base = 64512; }
    let v2 = muldiv(v, v, 65536);
    return fin(m, u, 65536 - muldiv(v2, 121, 16) - base);
  }
  if (x == 0 || x == 65536) { return fin(m, u, x); }   // expo and elastic end exactly
  let v6 = (65536 - x) * 10;               // 2^(10 x - 10) = 2^-(n + f): whole shifts and a cubic for 2^-f
  let f6 = v6 & 65535;
  let f2 = muldiv(f6, f6, 65536);
  let g = 65536 - muldiv(f6, 45340, 65536) + muldiv(f2, 15212, 65536) - muldiv(muldiv(f2, f6, 65536), 2647, 65536);
  g = g >> (v6 >> 16);
  if (f == 6) { return fin(m, u, g); }
  let s8 = sin((muldiv(x, 19200, 65536) - 20640) / 16.0);   // elastic: -2^(10x-10) sin(1200 x - 1290)
  return fin(m, u, 0 - muldiv(g, int(s8 * 16384) * 4, 65536));
}

/** Eased progress: ease(Ease.out_back, t), t and result Q16. */
export function ease(k: Ease, t: int): int {
  return ease_code(int(k), t);
}

/** n equal jumps (CSS steps(n, end)): 0 until the first jump, 65536 at t = 65536. */
export function ease_steps(n: int, t: int): int {
  let c = max(1, n);
  let u = clamp(t, 0, 65536);
  if (u >= 65536) { return 65536; }
  let n2 = muldiv(u, c, 65536);
  return muldiv(n2, 65536, c);
}

/** Q16 progress of ms in a span of dur ms, clamped to 0..65536 (dur <= 0 gives 65536). */
export function ease_t(ms: int, dur: int): int {
  if (dur <= 0) { return 65536; }
  return muldiv(clamp(ms, 0, dur), 65536, dur);
}

/** a -> b at progress t (Q16) along curve k: ease_lerp(0, 120, Ease.out_cubic, t). */
export function ease_lerp(a: int, b: int, k: Ease, t: int): int {
  let e = ease_code(int(k), t);
  return a + muldiv(b - a, e, 65536);
}

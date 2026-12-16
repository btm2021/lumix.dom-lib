// lumix/motion 0.1.0: small motions on element handles, built on tween (lumix.DOMScript docs/10 6.3, docs/11 4).
// Module-level variables are private to this module; only what a scene reaches is baked into it.
let pops = 0;

export const NHANH = 150ms;
export enum Huong { trai, phai }

// shake: x swings 2 px around where it is, back and forth (tween flags 2 loop + 4 ping-pong)
export function shake(e: el, ms: time) {
  let x = e.x;
  tween(e.x, x - 2, x + 2, ms, 6);
}

// pop: fade in quickly; returns how many pops this scene asked for
export function pop(e: el): int {
  pops++;
  tween(e.alpha, 0, 255, NHANH, 1);
  return pops;
}

export function lech(h: Huong): int {
  return h == Huong.trai ? -1 : 1;
}

// not exported and not called: never baked
function reset() {
  pops = 0;
}

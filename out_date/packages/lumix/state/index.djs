// lumix/state 0.1.0: small state machines with timers inside one scene (the scene-level machine is <program>,
// docs/10 section 4; this is for parts of a scene: a price row that blinks then rests, a game round). States are
// ints: pass int(MyState.x) and compare sm_state(m) == int(MyState.x) (an enum cannot be generic). Up to 4 machines.
// Card-safe: no callbacks; the scene reacts to sm_entered / sm_is after sm_step.

const NSM = 4;

let scur: int[4];      // state
let sprv: int[4];      // previous state
let sms: int[4];       // ms in the state
let saft: int[4];      // timed transition after this many ms, -1 none
let sto: int[4];       // ... to this state
let sent: int[4];      // 2: entered by sm_go (seen after the next step), 1: entered in the last step
let scnt: int[4];      // transitions so far
let nsm = 0;

/** New machine in state s0. Returns its id (0..3), -1 when full. */
export function sm_new(s0: int): int {
  if (nsm >= NSM) { return -1; }
  let m = nsm;
  nsm++;
  scur[m] = s0;
  sprv[m] = s0;
  saft[m] = -1;
  sent[m] = 2;
  return m;
}

function okm(m: int): bool {
  return m >= 0 && m < nsm;
}

/** Go to state s now (a timed transition set for the old state is dropped). Going to the same state restarts it. */
export function sm_go(m: int, s: int) {
  if (!okm(m)) { return; }
  sprv[m] = scur[m];
  scur[m] = s;
  sms[m] = 0;
  saft[m] = -1;
  sent[m] = 2;
  scnt[m]++;
}

/** In the current state, go to s after ms (counted from when the state was entered). */
export function sm_after(m: int, ms: time, s: int) {
  if (!okm(m)) { return; }
  saft[m] = max(0, int(ms));
  sto[m] = s;
}

/** Advance every machine by dt and fire due timed transitions. Call once per frame, then read sm_entered. */
export function sm_step(dt: time) {
  let d = clamp(int(dt), 0, 1000);
  let m = 0;
  while (m < nsm) {
    m++;
    let i = m - 1;
    sent[i] = sent[i] == 2 ? 1 : 0;
    let t = sms[i] + d;
    if (saft[i] >= 0 && t >= saft[i]) {
      let over = t - saft[i];
      sprv[i] = scur[i];
      scur[i] = sto[i];
      saft[i] = -1;
      sent[i] = 1;
      scnt[i]++;
      t = over;
    }
    sms[i] = min(t, 1000000000);
  }
}

/** Current state. */
export function sm_state(m: int): int {
  if (!okm(m)) { return -1; }
  return scur[m];
}

/** State before the last transition. */
export function sm_prev(m: int): int {
  if (!okm(m)) { return -1; }
  return sprv[m];
}

/** True when m is in state s. */
export function sm_is(m: int, s: int): bool {
  return okm(m) && scur[m] == s;
}

/** True for one step after m entered its state (sm_go counts from the next sm_step). */
export function sm_entered(m: int): bool {
  return okm(m) && sent[m] == 1;
}

/** ms since m entered its state. */
export function sm_ms(m: int): int {
  if (!okm(m)) { return 0; }
  return sms[m];
}

/** Transitions so far. */
export function sm_count(m: int): int {
  if (!okm(m)) { return 0; }
  return scnt[m];
}

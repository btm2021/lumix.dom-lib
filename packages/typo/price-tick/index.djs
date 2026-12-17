// typo/price-tick 0.1.0: A real price update adds an up or down indicator and briefly tints the value before returning to neutral.

let output: el;
let bound = false;
let duration = 1100;
let age = 1100;
let old = -1;
let tint: color = #ffffff;

export function pricetick_add(e: el) {
  output = e;
  bound = true;
}

export function pricetick_setup(durationIn: time) {
  duration = clamp(int(durationIn), 500, 4000);
  age = duration;
  old = -1;
}

export function pricetick_set(value: int) {
  let nextPrice = clamp(value, 0, 999999999);
  if (!bound || nextPrice == old) { return; }
  if (old < 0) {
    output.text = vnd(nextPrice);
    output.color = #ffeed4;
  } else {
    age = 0;
    tint = nextPrice > old ? #32fca6 : #ff535f;
    output.color = tint;
    output.text = (nextPrice > old ? "^ " : "v ") + vnd(nextPrice);
  }
  old = nextPrice;
}

export function pricetick_step(dt: time) {
  if (!bound || age >= duration) { return; }
  age = min(duration, age + clamp(int(dt), 0, 100));
  let k = max(0, 2 * age - duration);
  output.color = mix(tint, #ffeed4, fix(k) / duration);
  if (age == duration) { output.text = vnd(old); }
}

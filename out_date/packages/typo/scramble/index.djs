// typo/scramble 0.1.0: Seeded code-wheel reveal on one text element; the complete original Unicode string is restored.

let label: el;
let bound = false;
let answer: str(48) = "";
let duration = 2400;
let t = 0;
let last = -1;

export function scramble_add(e: el) {
  label = e;
  bound = true;
}

export function scramble_setup(durationIn: time) {
  duration = clamp(int(durationIn), 1600, 8000);
}

// The random suffix never needs more than 16 ASCII slots.
export function scramble_show(value: str(48)) {
  answer = value;
  t = 0;
  last = -1;
}

export function scramble_step(dt: time) {
  if (!bound || t >= duration) { return; }
  t = min(duration, t + clamp(int(dt), 0, 100));
  let size = len(answer);
  if (t >= duration || size > 16) {
    label.text = answer;
    t = duration;
    return;
  }
  let k = t / 220;
  if (k == last) { return; }
  last = k;
  let count = size * t / duration;
  label.text = sub(answer, 0, count) + sub("X7Z3N4K9P6B2F8CW5U2D4Y7R6Q9J3M8A", rand(16), size - count);
}

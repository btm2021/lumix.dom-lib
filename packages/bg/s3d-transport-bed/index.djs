// bg/s3d-transport-bed · Lumix geometric instruments, edition D.
let W = 192;
    let H = 64;
    let cycle = 5600;
    let clockMs = 0;
    let ph = 0;

    export function setup(w: int, h: int, periodIn: time) {
      W = max(16, w);
      H = max(12, h);
      cycle = clamp(int(periodIn), 2400, 12000);
      clockMs = 0;
      ph = 0;
    }

    export function step(dt: time) {
      clockMs = (clockMs + clamp(int(dt), 0, 100)) % cycle;
      ph = clockMs * 256 / cycle;
    }

export function paint() {
  clear(#08080f);
  fill(0, H / 6, W, 3, #191529);
  fill(0, H * 5 / 6, W, 3, #191529);
  let i = 0;
  while (i < 12) {
    let x = ((i * 16 + ph / 2) % 192) * W / 192;
    let x2 = ((191 + i * 16 - ph / 2) % 192) * W / 192;
    let k = i % 4 == 2 ? 6 : 3;
    fill(x, H / 6 - k, 5, k, #42345c);
    fill(x2, H * 5 / 6 + 3, 4, k, #2d2344);
    fill(x - 2, H / 6, 2, 3, #665174);
    fill(x2 + 6, H * 5 / 6, 2, 3, #665174);
    i++;
  }
}

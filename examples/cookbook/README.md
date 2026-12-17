# Sổ tay kỹ thuật (cookbook)

Mỗi cảnh một kỹ thuật, có chú thích tiếng Việt ở đầu file và trong script. Cảnh nào cũng dịch được bằng compiler thật và chạy
trên runtime của card (0 lần cắt ngân sách, hai lần chạy cùng kết quả). Luật đầy đủ: [`AGENTS.md`](../../AGENTS.md).

| Cảnh | Kỹ thuật |
|---|---|
| `01-text.dom` | chữ tĩnh, ba font có sẵn (5x7, pixel8, pixel16), màu, canh lề, nền div |
| `02-ttf-font.dom` | `@font-face` TTF (Google Fonts), `unicode-range` cho chữ động, `max=` |
| `03-marquee.dom` | chữ chạy `text-overflow: scroll` (chỉ chữ tĩnh, sang trái) |
| `04-live-text.dom` | chữ động `.text`, `str pad vnd`, `every()`, màu theo ngưỡng |
| `05-params.dom` | `param` int / color / str / bool, `on("param:…")` |
| `06-tween.dom` | `tween()` / `done()` của lõi (card tự nội suy) |
| `07-css-tracks.dom` | `@track` + `tracks:` (enter, loop), `animation: pulse`, bẫy cỡ `.pdp` |
| `08-programs.dom` | `<program dur>` (trang), `go()` |
| `09-timeline.dom` | gói `lumix/timeline` + `lumix/ease`: kênh, chồng, lặp |
| `10-canvas.dom` | canvas: `clear fill pixel text`, bảng màu hằng, thứ tự vẽ |
| `11-particles.dom` | `<particles>` preset và tự chỉnh, bật/tắt bằng `alpha` |
| `12-image.dom` | `<img>` từ `.bin` RGB phẳng, lia chậm |
| `13-qr.dom` | `<qr>` |
| `14-events.dom` | `every`, `after`, `data` + `on("data:…")` |
| `15-handles.dom` | `el`, `all(".lớp")`, so le bằng `sin` |
| `16-clock.dom` | `sys/clock`: `clock()`, `weekday()` |
| `17-color.dom` | `rgb()`, `mix()` cho màu phần tử |
| `18-use-packages.dom` | dùng gói dom-lib (`bg/aurora` + `typo/bounce-in`): dạng của cảnh test |

Chạy thử:

```sh
node devkit/lumix.mjs compile examples/cookbook/10-canvas.dom
node devkit/lumix.mjs preview examples/cookbook/10-canvas.dom --at 1000,2500 --out /tmp/pv
# máy Lumix (native): mọi cảnh, kiểm 1000 khung x 2 lần
LUMIX_CR=../lumix.compiler-runtime python3 -I -B examples/build.py --dir examples/cookbook --check
```

## Nguồn tài sản

| File | Nguồn | Giấy phép |
|---|---|---|
| `assets/combo.bin` (100x80, RGB phẳng) | [Liu's Beef & Lamb Platter.jpg](https://commons.wikimedia.org/wiki/File:Liu%27s_Beef_%26_Lamb_Platter.jpg), StoppedTime, Wikimedia Commons; đã cắt, thu nhỏ | CC0 |
| `assets/fonts/BeVietnamPro-Bold.ttf` | [google/fonts ofl/bevietnampro](https://github.com/google/fonts/tree/main/ofl/bevietnampro) | SIL OFL 1.1 (`assets/fonts/OFL-BeVietnamPro.txt`) |

Đổi ảnh PNG sang `.bin` (Pillow): `im = Image.open(p).convert("RGB"); r, g, b = im.split(); open(o, "wb").write(r.tobytes() + g.tobytes() + b.tobytes())`.

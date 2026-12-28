# typo/bar-drop-light 0.1.0

Các vạch màu rơi từ trên xuống từng vạch một, chạm vị trí của mình thì nảy lên một nhịp rồi lắng. Mỗi lần chạm, chữ ghép với vạch đó chớp trắng một thoáng rồi về màu của nó và giữ sáng. Hợp cho điện trở đọc mã màu, ngăn kéo, thanh chốt, bàn phím.

## API

- `bardroplight_add(bar: el, word: el)`: mỗi cặp một lần, theo thứ tự đọc (tối đa 8). `bar` là `<div>` rỗng có nền màu; `word` là `<text>` (cần `text-overflow: clip` nếu chữ do script ghi, ở đây script chỉ đổi màu và độ mờ).
- `bardroplight_setup(startms, stagger, fallms, settlems, hoppx, dropd, flashms, period)`: một lần ở `init()`.
- `bardroplight_step(dt: time)`: mỗi khung ở `update()`.

| Đối số | Gợi ý | Khoảng | Ý nghĩa |
|---|---|---|---|
| `startms` | 400 | 0..20000 | chờ trước vạch đầu (ms) |
| `stagger` | 450 | 0..2000 | cách nhau giữa hai vạch (ms) |
| `fallms` | 280 | 80..2000 | một lần rơi (ms) |
| `settlems` | 220 | 1..1000 | nảy và lắng (ms) |
| `hoppx` | 5 | 0..12 | độ cao nảy (px) |
| `dropd` | 40 | 8..120 | độ cao rơi (px) |
| `flashms` | 120 | 0..500 | chữ chớp trắng (ms) |
| `period` | 30000 | 1000..60000 | chu kỳ, sau đó đặt lại |

Trước khi vạch rơi, vạch ẩn và chữ mờ; vạch chạm rồi thì chữ sáng hẳn tới hết chu kỳ.

## Ví dụ

Xem `packages/TESTS/scenes/typo-bar-drop-light.dom` (cảnh thử 192x64, bốn vạch, bốn chữ).

```
import { bardroplight_add, bardroplight_setup, bardroplight_step } from "typo/bar-drop-light";
function init() {
  bardroplight_add(#b0, #w0); bardroplight_add(#b1, #w1);
  bardroplight_setup(400, 450, 280, 220, 5, 40, 120, 4000);
}
function update(dt: time) { bardroplight_step(dt); }
```

Vạch phải đặt ở vị trí cuối (chân) trong cảnh; gói đọc `y` lúc `add` làm vị trí nghỉ. Đặt `dropd` đủ lớn để vạch xuất phát ngoài mép trên nếu muốn rơi từ mép tấm.

## Chi phí

Dưới 10 bước VM mỗi khung (đo bằng `lf fx check`), chỉ ghi `y`, `alpha`, `color` của các phần tử.

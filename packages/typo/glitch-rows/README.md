# typo/glitch-rows 0.1.0

Nhiễu kỹ thuật số theo lát: chữ sạch đứng đọc phần lớn thời gian; thỉnh thoảng (có hạt `rand`, đều đặn) các dải ngang của chữ bị
xé lệch sang hai bên trong vài khung (`warp="rows steps 96 0"`: bảng lệch theo khối 6 hàng, biên độ và pha nhảy ngẫu nhiên), một
bóng xanh lơ lệch màu lóe phía sau, rồi chữ khớp lại. Hợp công nghệ, game, thời trang đường phố.

**Khác gì gói gần nhất:** `typo/glitch` rung cả một chữ cái và đổi màu; gói này xé chữ theo dải hàng ngang (lệch từng lát điểm ảnh) như tín hiệu video hỏng.

## Dùng

Chữ có `warp="rows steps 96 0"` (96 = chiều cao một chu kỳ bảng; mỗi lát = 1/16 của nó, 6 px) cho `glitchrows_add(e)`; tuỳ chọn một bản
chữ màu lệch (xanh lơ/hồng) cùng hộp, đặt dưới, cho `glitchrows_ghost(e)`. `glitchrows_setup(every, tear, burst)` trong `init()`,
`glitchrows_step(dt)` trong `update()`; `<script seed="…">` đổi kiểu nhiễu.

## API

- `glitchrows_add(e: el)`
- `glitchrows_ghost(e: el)`
- `glitchrows_setup(every: time, tear: int, burst: time)`
- `glitchrows_step(dt: time)`

| Tham số (`glitchrows_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `every` | 2600 | 600..20000 | Khoảng giữa hai lần nhiễu (ms) |
| `tear` | 6 | 1..24 | Độ xé ngang (px) |
| `burst` | 360 | 100..1500 | Thời gian nhiễu (ms) |

## Cần (`needs` trong lumix.json)

- `text-warp`: thuộc tính `warp=` của chữ và `warp_amp`/`warp_phase` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-glitch-rows.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #020206"></div>
<div rect="0,13,192,39"><text id="gh" class="c" style="font-family: be-vietnam; font-size: 30px; color: #00e0ff; text-align: center">GIẢM 50%</text></div>
<div rect="0,13,192,39"><text id="gt" class="k" warp="rows steps 96 0" style="font-family: be-vietnam; font-size: 30px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
</scene>
<script seed="7">
import { glitchrows_add, glitchrows_ghost, glitchrows_setup, glitchrows_step } from "typo/glitch-rows";
function init() {
  glitchrows_add(#gt);
  glitchrows_ghost(#gh);
  glitchrows_setup(2600ms, 6, 360ms);
}
function update(dt: time) { glitchrows_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 0 bước VM/khung, 0 lần cắt; cảnh thử dùng **4 giá trị script**
(trần 256 mỗi cảnh). Chữ 2 giá trị (`warp_amp`, `warp_phase`), bóng 2 (`x`, `alpha`).

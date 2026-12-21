# typo/fill-frames 0.1.0

Clip/GIF trong lòng chữ: cảnh xếp các khung của clip chồng dọc thành một ảnh lấp (`fill="assets/lua 64x256"` = 8 khung 64×32),
gói nhảy `fill_y` từng khung theo `fps`, lặp hoặc chạy tới rồi lùi. Lửa cháy trong chữ "LẨU CAY", sóng biển trong "BIỂN", pháo
hoa trong "TẾT"… Chữ đứng yên, đọc được suốt; chỉ hình bên trong chuyển động.

**Khác gì gói gần nhất:** `typo/fill-flow`/`fill-drift` trượt một ảnh tĩnh; gói này phát dãy khung (hình động thật) trong nét chữ.

## Dùng

Ảnh lấp là các khung xếp dọc, cùng bề rộng, mỗi khung cao `frame_h`. Tạo `.bin` từ GIF: tách khung, xếp dọc, ghi RGB phẳng (như
ảnh `<img>`). `fillframes_add(e)` (tối đa 32 phần tử), `fillframes_setup(frame_h, frames, fps, pingpong)` trong `init()`,
`fillframes_step(dt)` trong `update()`. Cảnh thử dùng dải màu chéo 64×256 làm "clip" (không mang ảnh vào gói).

## API

- `fillframes_add(e: el)`
- `fillframes_setup(frame_h: int, frames: int, fps: int, pingpong: bool)`
- `fillframes_step(dt: time)`

| Tham số (`fillframes_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `frame_h` | 32 | 1..512 | Cao mỗi khung (px) |
| `frames` | 8 | 1..64 | Số khung |
| `fps` | 10 | 1..30 | Khung mỗi giây |
| `pingpong` | False | bool | Chạy tới rồi chạy lùi |

## Cần (`needs` trong lumix.json)

- `text-fill`: thuộc tính `fill=` của chữ và `fill_x`/`fill_y` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-fill-frames.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #000000"></div>
<div rect="0,10,192,44"><text id="fr" class="k" fill="linear-gradient(135deg, #200040, #ff3080, #ffe060, #ff3080) 64x256" style="font-family: be-vietnam; font-size: 34px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { fillframes_add, fillframes_setup, fillframes_step } from "typo/fill-frames";
function init() {
  fillframes_add(#fr);
  fillframes_setup(32, 8, 10, false);
}
function update(dt: time) { fillframes_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 2 bước VM/khung, 0 lần cắt; cảnh thử dùng **1 giá trị script**
(trần 256 mỗi cảnh). Mỗi phần tử 1 giá trị (`fill_y`). Ảnh 64×256 RGB = 48 KB trong .pdp.

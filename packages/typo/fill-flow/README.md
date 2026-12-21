# typo/fill-flow 0.1.0

Chất liệu trong lòng chữ (`fill=`) chảy đều theo một trong tám hướng: dải cầu vồng chéo trôi, sọc kẹo chạy, ảnh lặp (vải, gỗ,
lửa) trượt. Chữ đứng yên; vòng lặp liền vì vị trí quay vòng theo đúng cỡ ảnh lấp (`tile_w`, `tile_h`). Tốc độ chậm (8–30 px/s)
hợp biển nhìn xa.

**Khác gì gói gần nhất:** `typo/fill-drift` trôi qua lại theo đường cong (Ken Burns, không lặp tuyến tính); gói này chảy một chiều liên tục; `typo/gradient-flow` đổi màu từng chữ cái chứ không trượt ảnh trong nét.

## Dùng

Chữ có `fill="..."` (README kho, mục Chữ lồng ảnh). `fillflow_add(e)` cho từng phần tử (tối đa 32),
`fillflow_setup(dir, speed, tile_w, tile_h)` trong `init()` với `tile_w × tile_h` đúng cỡ ảnh lấp (dải màu sinh mặc định 64×64,
hoặc cỡ ghi sau `)`), `fillflow_step(dt)` trong `update()`.

## API

- `fillflow_add(e: el)`
- `fillflow_setup(dir: int, speed: int, tile_w: int, tile_h: int)`
- `fillflow_step(dt: time)`

| Tham số (`fillflow_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `dir` | chéo xuống phải | phải|chéo xuống phải|xuống|chéo xuống trái|trái|chéo lên trái|lên|chéo lên phải | Hướng chảy |
| `speed` | 16 | 1..120 | Tốc độ (px/giây) |
| `tile_w` | 64 | 1..1024 | Bề rộng ảnh lấp (px) |
| `tile_h` | 32 | 1..4096 | Bề cao ảnh lấp (px) |

## Cần (`needs` trong lumix.json)

- `text-fill`: thuộc tính `fill=` của chữ và `fill_x`/`fill_y` trong script: compiler lumix.compiler-runtime nhánh fx-text (chưa đẩy lên v2); runtime card 1.7.4 chạy được

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-fill-flow.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #000000"></div>
<div rect="0,10,192,44"><text id="ff" class="k" fill="linear-gradient(45deg, #ff2a2a, #ffb020, #fff060, #30e070, #30a0ff, #a040ff) 64x32" style="font-family: be-vietnam; font-size: 34px; color: #ffffff; text-align: center">GIẢM 50%</text></div>
</scene>
<script>
import { fillflow_add, fillflow_setup, fillflow_step } from "typo/fill-flow";
function init() {
  fillflow_add(#ff);
  fillflow_setup(1, 16, 64, 32);
}
function update(dt: time) { fillflow_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 1 bước VM/khung, 0 lần cắt; cảnh thử dùng **2 giá trị script**
(trần 256 mỗi cảnh). Mỗi phần tử 2 giá trị (`fill_x`, `fill_y`).

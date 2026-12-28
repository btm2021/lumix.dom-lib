# typo/print-head 0.1.0

Đầu in phát sáng (một `<div>` mảnh ngang) chạy từ đỉnh xuống, mỗi nhịp in thêm vài hàng điểm ảnh của chữ (cửa sổ cắt sống
`clip_h` tăng theo bậc), như máy in nhiệt / máy in 3D. In xong đầu in tắt, chữ đứng đọc; cuối chu kỳ "giấy" cuốn lên: các hàng
trên cùng biến mất trước (`clip_y`) cho tới hết, rồi in lại.

**Khác gì gói gần nhất:** `typo/wiper-bar` quét ngang, mượt, có thanh lau đi lại; gói này đi dọc theo từng bậc hàng điểm ảnh, có nhịp máy và kiểu cuốn giấy khi xoá.

## Dùng

Một `<text>` (không tách) cho `printhead_add(e)`; một `<div>` không con cao 1–2 px, rộng bằng hộp chữ, màu sáng cho
`printhead_head(e)` (đặt ở đỉnh hộp chữ). `printhead_setup(period, rows, tick)` trong `init()`, `printhead_step(dt)` trong
`update()`. Mặc định in 2 hàng mỗi 60 ms: chữ cao 30 px in xong trong ~0,9 s.

## API

- `printhead_add(e: el)`
- `printhead_head(e: el)`
- `printhead_setup(period: time, rows: int, tick: time)`
- `printhead_step(dt: time)`

| Tham số (`printhead_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 5600 | 3000..16000 | Chu kỳ (ms) |
| `rows` | 2 | 1..6 | Số hàng mỗi nhịp in |
| `tick` | 60 | 20..400 | Nhịp in (ms) |

## Cần (`needs` trong lumix.json)

- `clip`: cửa sổ cắt sống (`w`, `h`, `clip_*`): runtime card sau flux 1.7.4 (DP_LF_CLIP), compiler lumix.compiler-runtime v2 từ 62f5137

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-print-head.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #050505"></div>
<div rect="0,18,192,29"><text id="pt" class="k" style="font-family: be-vietnam; font-size: 23px; color: #7cff6a; text-align: center">KHAI TRƯƠNG</text></div>
<div id="hd" rect="4,18,184,1" style="background: #ffffff"></div>
</scene>
<script>
import { printhead_add, printhead_head, printhead_setup, printhead_step } from "typo/print-head";
function init() {
  printhead_add(#pt);
  printhead_head(#hd);
  printhead_setup(5600ms, 2, 60ms);
}
function update(dt: time) { printhead_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 2 bước VM/khung, 0 lần cắt; cảnh thử dùng **4 giá trị script**
(trần 256 mỗi cảnh). 4 giá trị (chữ `clip_y`, `clip_h`; đầu in `y`, `alpha`).

# typo/blinds 0.1.0

Rèm lá sách: chữ chia thành 3–8 lá ngang; mỗi lá là một bản của chữ chỉ hiện dải của nó qua cửa sổ cắt sống, mở từ một vạch
mảnh ở giữa lá ra đủ lá như lá rèm xoay. Các lá mở lần lượt từ trên xuống, chữ đứng đọc, rồi các lá xoay khép lại. Cho các bản
màu xen kẽ (ví dụ trắng/vàng) thì lúc mở thấy rõ từng lá, khép đủ thì chữ thành hai màu sọc.

**Khác gì gói gần nhất:** Các gói chữ cũ không có cửa sổ cắt nên không làm được lá rèm; `bg/s3d-slat-screen` là nền lá rèm, không cắt chữ.

## Dùng

K bản `<text>` cùng chữ, cùng hộp (không tách), K = 3..8; gọi `blinds_add(e)` theo thứ tự lá từ trên xuống.
`blinds_setup(period, turn, stagger)` trong `init()`, `blinds_step(dt)` trong `update()`. Mỗi bản thêm một lớp chữ: chữ to,
K = 4 là vừa.

## API

- `blinds_add(e: el)`
- `blinds_setup(period: time, turn: time, stagger: time)`
- `blinds_step(dt: time)`

| Tham số (`blinds_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 5600 | 3000..16000 | Chu kỳ (ms) |
| `turn` | 600 | 200..3000 | Thời gian xoay một lá (ms) |
| `stagger` | 90 | 0..500 | Trễ giữa các lá (ms) |

## Cần (`needs` trong lumix.json)

- `clip`: cửa sổ cắt sống (`w`, `h`, `clip_*`): runtime card sau flux 1.7.4 (DP_LF_CLIP), compiler lumix.compiler-runtime v2 từ 62f5137

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-blinds.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #06040c"></div>
<div rect="0,18,192,29"><text id="b0" class="k" style="font-family: be-vietnam; font-size: 23px; color: #ffffff; text-align: center">KHAI TRƯƠNG</text></div>
<div rect="0,18,192,29"><text id="b1" class="k" style="font-family: be-vietnam; font-size: 23px; color: #ffc020; text-align: center">KHAI TRƯƠNG</text></div>
<div rect="0,18,192,29"><text id="b2" class="k" style="font-family: be-vietnam; font-size: 23px; color: #ffffff; text-align: center">KHAI TRƯƠNG</text></div>
<div rect="0,18,192,29"><text id="b3" class="k" style="font-family: be-vietnam; font-size: 23px; color: #ffc020; text-align: center">KHAI TRƯƠNG</text></div>
</scene>
<script>
import { blinds_add, blinds_setup, blinds_step } from "typo/blinds";
function init() {
  blinds_add(#b0);
  blinds_add(#b1);
  blinds_add(#b2);
  blinds_add(#b3);
  blinds_setup(5600ms, 600ms, 90ms);
}
function update(dt: time) { blinds_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 41 bước VM/khung, 0 lần cắt; cảnh thử dùng **8 giá trị script**
(trần 256 mỗi cảnh). Mỗi lá 2 giá trị (`clip_y`, `clip_h`).

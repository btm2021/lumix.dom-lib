# typo/two-tone-meet 0.1.0

Chữ hai màu: nửa trên (màu A) rơi từ trên xuống, nửa dưới (màu B) trồi từ dưới lên, khớp nhau ở đường nối. Chữ giữ nguyên, rồi
đường nối màu trượt chậm xuống chân chữ (màu A tràn xuống) và trượt ngược lên đỉnh (màu B tràn lên), về giữa; cuối chu kỳ hai
nửa rời nhau theo hướng đã vào. Hai bản chữ, mỗi bản một nửa qua cửa sổ cắt sống. Chữ hiện đủ suốt phần giữa chu kỳ.

**Khác gì gói gần nhất:** `typo/s3d-datum-pair` dời hai nửa của từ về một đường chuẩn (theo chữ cái); gói này cắt ngang nét chữ thành hai màu và cho đường nối màu chạy dọc chữ.

## Dùng

Hai `<text>` cùng chữ, cùng hộp, khác màu: `twotonemeet_top(trên)` và `twotonemeet_bottom(dưới)` (hai hàm riêng: compiler biết mỗi bản chỉ bị ghi hai thuộc tính),
`twotonemeet_setup(period, seam)` trong `init()`, `twotonemeet_step(dt)` trong `update()`. Hai nửa bị cắt bởi hộp `<div>` của
chúng khi đi vào, nên hộp chữ là khung lộ.

## API

- `twotonemeet_top(e: el)`
- `twotonemeet_bottom(e: el)`
- `twotonemeet_setup(period: time, seam: int)`
- `twotonemeet_step(dt: time)`

| Tham số (`twotonemeet_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 6400 | 3000..16000 | Chu kỳ (ms) |
| `seam` | 50 | 20..80 | Đường nối lúc khớp (% chiều cao) |

## Cần (`needs` trong lumix.json)

- `clip`: cửa sổ cắt sống (`w`, `h`, `clip_*`): runtime card sau flux 1.7.4 (DP_LF_CLIP), compiler lumix.compiler-runtime v2 từ 62f5137

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-two-tone-meet.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #06040a"></div>
<div rect="0,18,192,29"><text id="ta" class="k" style="font-family: be-vietnam; font-size: 23px; color: #ffd020; text-align: center">KHAI TRƯƠNG</text></div>
<div rect="0,18,192,29"><text id="tb" class="k" style="font-family: be-vietnam; font-size: 23px; color: #20c0ff; text-align: center">KHAI TRƯƠNG</text></div>
</scene>
<script>
import { twotonemeet_top, twotonemeet_bottom, twotonemeet_setup, twotonemeet_step } from "typo/two-tone-meet";
function init() {
  twotonemeet_top(#ta);
  twotonemeet_bottom(#tb);
  twotonemeet_setup(6400ms, 50);
}
function update(dt: time) { twotonemeet_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 5 bước VM/khung, 0 lần cắt; cảnh thử dùng **4 giá trị script**
(trần 256 mỗi cảnh). 4 giá trị (mỗi bản `y` và một cạnh cắt).

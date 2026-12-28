# typo/mask-rise 0.1.0

Chữ trồi lên từ một khe ẩn ngay dưới chân chữ: mỗi chữ cái nằm sẵn dưới đường chân, bị cắt bởi cửa sổ cắt sống (`clip_h`)
nên chỉ phần đã lên khỏi khe mới hiện. Lần lượt từng chữ trồi lên, nảy quá vài điểm ảnh rồi đứng yên (đọc được), cuối chu kỳ
chìm xuống khe theo cùng thứ tự rồi lặp. Kiểu "mask reveal" của quảng cáo truyền hình, gọn và rõ trên LED nhìn xa.

**Khác gì gói gần nhất:** `typo/s3a-concourse-reveal`, `typo/slide-in` dời chữ và đổi độ mờ; gói này cắt chữ sống bằng `clip_h` nên chữ hiện ra từ một mép thật, không mờ dần.

## Dùng

Chữ tách từng ký tự (`text-split: char`, mọi phông pixel/TTF) hoặc mỗi chữ cái một phần tử `<text>`. Gọi `maskrise_add(e)` theo
thứ tự đọc (tối đa 32), `maskrise_setup(period, stagger, overshoot)` một lần trong `init()`, `maskrise_step(dt)` trong `update()`.
Hộp của mỗi chữ chính là khe: phần dưới chân hộp không bao giờ hiện, nên đặt hộp chữ đúng chiều cao dòng.

## API

- `maskrise_add(e: el)`
- `maskrise_setup(period: time, stagger: time, overshoot: int)`
- `maskrise_step(dt: time)`

| Tham số (`maskrise_setup`) | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `period` | 5200 | 2500..16000 | Chu kỳ (ms) |
| `stagger` | 70 | 0..400 | Trễ giữa các chữ (ms) |
| `overshoot` | 3 | 0..8 | Nảy quá (px) |

## Cần (`needs` trong lumix.json)

- `clip`: cửa sổ cắt sống (`w`, `h`, `clip_*`): runtime card sau flux 1.7.4 (DP_LF_CLIP), compiler lumix.compiler-runtime v2 từ 62f5137

## Ví dụ (cảnh thử `packages/TESTS/scenes/typo-mask-rise.dom`)

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #06070c"></div>
<div id="ln" rect="8,47,176,1" style="background: #3a2a10"></div>
<div rect="0,18,192,29"><text id="h" class="k" style="font-family: be-vietnam; font-size: 23px; color: #ffc830; text-align: center; text-split: char">KHAI TRƯƠNG</text></div>
</scene>
<script>
import { maskrise_add, maskrise_setup, maskrise_step } from "typo/mask-rise";
function init() {
  for (e, i in all(".k")) { maskrise_add(e); }
  maskrise_setup(5200ms, 70ms, 3);
}
function update(dt: time) { maskrise_step(dt); }
</script>
```

## Card

Đo bằng dpv_play (dp + VM của card trên máy), 1000 khung: tối đa 41 bước VM/khung, 0 lần cắt; cảnh thử dùng **20 giá trị script**
(trần 256 mỗi cảnh). Mỗi chữ 2 giá trị (`y`, `clip_h`).

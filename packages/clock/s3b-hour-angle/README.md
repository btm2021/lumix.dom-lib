# clock/s3b-hour-angle 0.1.0

Hiện góc quy ước theo giờ: trừ mốc giữa ngày đã đặt, cứ 240 giây đổi một độ, chuẩn hoá từ −180 đến 179. Không phải dữ liệu thiên văn thật.

## API

`s3b_hour_angle_setup(e: el, noonmin: int)` gắn dòng chính; `s3b_hour_angle_bind(e: el)` gắn dòng phụ; `s3b_hour_angle_tick()` nhận giờ địa phương từ `sys/clock` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

| Tham số | Mặc định | Miền |
|---|---|---|
| `noonmin` Mốc giữa ngày (phút) | 720 | 0–1439 |


## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Góc giờ biểu kiến</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#eac0a0;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">GOC -60 DO</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s3b_hour_angle_setup, s3b_hour_angle_bind, s3b_hour_angle_tick } from "clock/s3b-hour-angle";
function init() { s3b_hour_angle_setup(#result, 720); s3b_hour_angle_bind(#details); s3b_hour_angle_tick(); }
function update(dt: time) { s3b_hour_angle_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s3b-hour-angle.dom`. Không cần mạng hay tài nguyên ngoài gói.

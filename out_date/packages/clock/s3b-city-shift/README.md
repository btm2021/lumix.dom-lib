# clock/s3b-city-shift 0.1.0

Đồng hồ nơi thứ hai dịch theo số phút đặt trước so với card, cả vòng qua nửa đêm. Không tự áp quy tắc giờ mùa hè.

## API

`s3b_city_shift_setup(e: el, delta: int)` gắn dòng chính; `s3b_city_shift_bind(e: el)` gắn dòng phụ; `s3b_city_shift_tick()` nhận giờ địa phương từ `sys/clock` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

| Tham số | Mặc định | Miền |
|---|---|---|
| `delta` Phút chênh | -300 | -1439–1439 |


## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Giờ hai nơi</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#b7edf0;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">CARD 00:00:00</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s3b_city_shift_setup, s3b_city_shift_bind, s3b_city_shift_tick } from "clock/s3b-city-shift";
function init() { s3b_city_shift_setup(#result, -300); s3b_city_shift_bind(#details); s3b_city_shift_tick(); }
function update(dt: time) { s3b_city_shift_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s3b-city-shift.dom`. Không cần mạng hay tài nguyên ngoài gói.

# clock/s3b-daylight-window 0.1.0

Hiện giờ địa phương và khoảng chiếu sáng đã đặt. Hai mốc là phút trong ngày do người dùng nhập, không dự đoán mọc/lặn thật.

## API

`s3b_daylight_window_setup(e: el, startmin: int, endmin: int)` gắn dòng chính; `s3b_daylight_window_bind(e: el)` gắn dòng phụ; `s3b_daylight_window_tick()` nhận giờ địa phương từ `sys/clock` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

| Tham số | Mặc định | Miền |
|---|---|---|
| `startmin` Bắt đầu | 360 | 0–1438 |
| `endmin` Kết thúc | 1080 | 1–1439 |


## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Giờ chiếu sáng</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#f1dd89;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">TRONG KHOANG SANG</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s3b_daylight_window_setup, s3b_daylight_window_bind, s3b_daylight_window_tick } from "clock/s3b-daylight-window";
function init() { s3b_daylight_window_setup(#result, 360, 1080); s3b_daylight_window_bind(#details); s3b_daylight_window_tick(); }
function update(dt: time) { s3b_daylight_window_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s3b-daylight-window.dom`. Không cần mạng hay tài nguyên ngoài gói.

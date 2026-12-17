# clock/s3b-civil-day-elapsed 0.1.0

Tiến độ tính phần nghìn số giây bản địa trên 86.400 giây hiển thị. Không phải đồng hồ đơn điệu; đồng hồ card chỉnh giờ thì tỷ lệ đổi theo.

## API

`s3b_civil_day_elapsed_setup(e: el)` gắn dòng chính; `s3b_civil_day_elapsed_bind(e: el)` gắn dòng phụ; `s3b_civil_day_elapsed_tick()` nhận giờ địa phương từ `sys/clock` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Tiến độ trong ngày</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#e0abc4;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">333/1000 NGAY</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s3b_civil_day_elapsed_setup, s3b_civil_day_elapsed_bind, s3b_civil_day_elapsed_tick } from "clock/s3b-civil-day-elapsed";
function init() { s3b_civil_day_elapsed_setup(#result); s3b_civil_day_elapsed_bind(#details); s3b_civil_day_elapsed_tick(); }
function update(dt: time) { s3b_civil_day_elapsed_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s3b-civil-day-elapsed.dom`. Không cần mạng hay tài nguyên ngoài gói.

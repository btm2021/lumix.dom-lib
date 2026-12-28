# clock/s3b-five-minute-table 0.1.0

Dòng chính báo giờ bản địa; dòng dưới đánh dấu khung năm phút trong giờ. Tại 59:59, khoảng hiện 55–59 rồi quay về 00–04.

## API

`s3b_five_minute_table_setup(e: el)` gắn dòng chính; `s3b_five_minute_table_bind(e: el)` gắn dòng phụ; `s3b_five_minute_table_tick()` nhận giờ địa phương từ `sys/clock` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Khung năm phút</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#f1dd89;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">PHUT 00-04</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s3b_five_minute_table_setup, s3b_five_minute_table_bind, s3b_five_minute_table_tick } from "clock/s3b-five-minute-table";
function init() { s3b_five_minute_table_setup(#result); s3b_five_minute_table_bind(#details); s3b_five_minute_table_tick(); }
function update(dt: time) { s3b_five_minute_table_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s3b-five-minute-table.dom`. Không cần mạng hay tài nguyên ngoài gói.

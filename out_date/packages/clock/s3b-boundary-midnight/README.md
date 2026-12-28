# clock/s3b-boundary-midnight 0.1.0

Dòng chính là thời gian tới 00:00 kế tiếp; khi đúng nửa đêm, bắt đầu lại 24:00:00. Dòng phụ luôn ghi giờ card hiện tại.

## API

`s3b_boundary_midnight_setup(e: el)` gắn dòng chính; `s3b_boundary_midnight_bind(e: el)` gắn dòng phụ; `s3b_boundary_midnight_tick()` nhận giờ địa phương từ `sys/clock` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Đếm ngược 00:00</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#9ed9e8;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">CARD 00:00:00</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s3b_boundary_midnight_setup, s3b_boundary_midnight_bind, s3b_boundary_midnight_tick } from "clock/s3b-boundary-midnight";
function init() { s3b_boundary_midnight_setup(#result); s3b_boundary_midnight_bind(#details); s3b_boundary_midnight_tick(); }
function update(dt: time) { s3b_boundary_midnight_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s3b-boundary-midnight.dom`. Không cần mạng hay tài nguyên ngoài gói.

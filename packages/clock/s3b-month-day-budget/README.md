# clock/s3b-month-day-budget 0.1.0

Hiện giờ và số ngày còn lại của tháng, không tính hôm nay. Bảng độ dài tháng có quy tắc năm nhuận Gregorian.

## API

`s3b_month_day_budget_setup(e: el)` gắn dòng chính; `s3b_month_day_budget_bind(e: el)` gắn dòng phụ; `s3b_month_day_budget_tick()` nhận giờ địa phương từ `sys/clock` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Ngày trong tháng</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#f1dd89;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">14 NGAY SAU HOM NAY</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s3b_month_day_budget_setup, s3b_month_day_budget_bind, s3b_month_day_budget_tick } from "clock/s3b-month-day-budget";
function init() { s3b_month_day_budget_setup(#result); s3b_month_day_budget_bind(#details); s3b_month_day_budget_tick(); }
function update(dt: time) { s3b_month_day_budget_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s3b-month-day-budget.dom`. Không cần mạng hay tài nguyên ngoài gói.

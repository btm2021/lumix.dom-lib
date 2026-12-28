# clock/s4b-cross-day-window 0.1.0

Báo đang trong hay ngoài ca tối. Với giờ kết thúc nhỏ hơn giờ bắt đầu, cửa sổ chạy qua 00:00; hai giờ trùng nhau xem là cấu hình lỗi.

## API

`s4b_cross_day_window_setup(e: el, opens: int, closes: int)` gắn dòng chính; `s4b_cross_day_window_bind(e: el)` gắn dòng phụ; `s4b_cross_day_window_tick()` nhận giờ địa phương từ `sys/util` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

| Tham số | Mặc định | Miền |
|---|---|---|
| `opens` Giờ bắt đầu | 20 | 0–23 |
| `closes` Giờ kết thúc | 9 | 0–23 |


## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Ca qua đêm</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#b7bceb;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">DANG TRONG CA</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s4b_cross_day_window_setup, s4b_cross_day_window_bind, s4b_cross_day_window_tick } from "clock/s4b-cross-day-window";
function init() { s4b_cross_day_window_setup(#result, 20, 9); s4b_cross_day_window_bind(#details); s4b_cross_day_window_tick(); }
function update(dt: time) { s4b_cross_day_window_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s4b-cross-day-window.dom`. Không cần mạng hay tài nguyên ngoài gói.

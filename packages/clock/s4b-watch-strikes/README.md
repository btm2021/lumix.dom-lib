# clock/s4b-watch-strikes 0.1.0

Chỉ số chuông đếm nửa giờ trong ca bốn tiếng từ mốc đặt, không điều khiển còi. Đầu ca đồng thời là chuông thứ tám kết thúc ca trước.

## API

`s4b_watch_strikes_setup(e: el, firsthour: int)` gắn dòng chính; `s4b_watch_strikes_bind(e: el)` gắn dòng phụ; `s4b_watch_strikes_tick()` nhận giờ địa phương từ `sys/util` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

| Tham số | Mặc định | Miền |
|---|---|---|
| `firsthour` Giờ ca gốc | 0 | 0–23 |


## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Chuông ca trực</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#f1dd89;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">CHUONG 8</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s4b_watch_strikes_setup, s4b_watch_strikes_bind, s4b_watch_strikes_tick } from "clock/s4b-watch-strikes";
function init() { s4b_watch_strikes_setup(#result, 0); s4b_watch_strikes_bind(#details); s4b_watch_strikes_tick(); }
function update(dt: time) { s4b_watch_strikes_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s4b-watch-strikes.dom`. Không cần mạng hay tài nguyên ngoài gói.

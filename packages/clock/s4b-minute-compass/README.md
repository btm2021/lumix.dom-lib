# clock/s4b-minute-compass 0.1.0

Vòng kim phút chia bốn phần hướng B–Đ–N–T, mỗi phần kéo dài chính xác mười lăm phút. Không đọc la bàn ngoài.

## API

`s4b_minute_compass_setup(e: el)` gắn dòng chính; `s4b_minute_compass_bind(e: el)` gắn dòng phụ; `s4b_minute_compass_tick()` nhận giờ địa phương từ `sys/util` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Vòng gom hướng</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#b3e4d6;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">HUONG BAC</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s4b_minute_compass_setup, s4b_minute_compass_bind, s4b_minute_compass_tick } from "clock/s4b-minute-compass";
function init() { s4b_minute_compass_setup(#result); s4b_minute_compass_bind(#details); s4b_minute_compass_tick(); }
function update(dt: time) { s4b_minute_compass_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s4b-minute-compass.dom`. Không cần mạng hay tài nguyên ngoài gói.

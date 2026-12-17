# clock/s4b-duty-beacon 0.1.0

Hiện đèn mô phỏng đang nghỉ hay sáng trong nhịp đã đặt, không xuất tín hiệu lên chân thiết bị. Chu kỳ quay lại lúc 00:00.

## API

`s4b_duty_beacon_setup(e: el, pulse: int, lit: int)` gắn dòng chính; `s4b_duty_beacon_bind(e: el)` gắn dòng phụ; `s4b_duty_beacon_tick()` nhận giờ địa phương từ `sys/util` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

| Tham số | Mặc định | Miền |
|---|---|---|
| `pulse` Chu kỳ (giây) | 18 | 1–1800 |
| `lit` Sáng (giây) | 4 | 1–1799 |


## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Pha đèn mô phỏng</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#eace8f;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">PHA SANG 1</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s4b_duty_beacon_setup, s4b_duty_beacon_bind, s4b_duty_beacon_tick } from "clock/s4b-duty-beacon";
function init() { s4b_duty_beacon_setup(#result, 18, 4); s4b_duty_beacon_bind(#details); s4b_duty_beacon_tick(); }
function update(dt: time) { s4b_duty_beacon_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s4b-duty-beacon.dom`. Không cần mạng hay tài nguyên ngoài gói.

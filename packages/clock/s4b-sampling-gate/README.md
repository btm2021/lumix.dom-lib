# clock/s4b-sampling-gate 0.1.0

Đếm tới mẫu kế tiếp theo epoch UTC và chu kỳ phút đã đặt. Qua nửa đêm chu kỳ không bị khởi động lại. Không kích hoạt đầu dò.

## API

`s4b_sampling_gate_setup(e: el, slotmin: int)` gắn dòng chính; `s4b_sampling_gate_bind(e: el)` gắn dòng phụ; `s4b_sampling_gate_tick()` nhận giờ địa phương từ `sys/util` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

| Tham số | Mặc định | Miền |
|---|---|---|
| `slotmin` Khoảng (phút) | 15 | 1–120 |


## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Đến lượt lấy mẫu</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#f1dd89;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">CARD 08:00:00</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s4b_sampling_gate_setup, s4b_sampling_gate_bind, s4b_sampling_gate_tick } from "clock/s4b-sampling-gate";
function init() { s4b_sampling_gate_setup(#result, 15); s4b_sampling_gate_bind(#details); s4b_sampling_gate_tick(); }
function update(dt: time) { s4b_sampling_gate_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s4b-sampling-gate.dom`. Không cần mạng hay tài nguyên ngoài gói.

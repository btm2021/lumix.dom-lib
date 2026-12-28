# clock/s4b-dawn-offset 0.1.0

Dòng phụ ghi số phút trước hoặc sau mốc sáng nhập tay. Không dự báo giờ mặt trời mọc, không tự lấy vị trí địa lý.

## API

`s4b_dawn_offset_setup(e: el, dawnmin: int)` gắn dòng chính; `s4b_dawn_offset_bind(e: el)` gắn dòng phụ; `s4b_dawn_offset_tick()` nhận giờ địa phương từ `sys/util` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

| Tham số | Mặc định | Miền |
|---|---|---|
| `dawnmin` Phút từ đầu ngày | 390 | 0–1439 |


## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Lệch giờ mốc sáng</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#f1dd89;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">+90 PHUT SO MOC</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s4b_dawn_offset_setup, s4b_dawn_offset_bind, s4b_dawn_offset_tick } from "clock/s4b-dawn-offset";
function init() { s4b_dawn_offset_setup(#result, 390); s4b_dawn_offset_bind(#details); s4b_dawn_offset_tick(); }
function update(dt: time) { s4b_dawn_offset_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s4b-dawn-offset.dom`. Không cần mạng hay tài nguyên ngoài gói.

# clock/s4b-berth-roster 0.1.0

Nhóm trực luân phiên 1–8 theo ngày lịch, mốc nhóm nhập tay. Nhãn chỉ là thứ tự gợi ý, không phân công nhân sự.

## API

`s4b_berth_roster_setup(e: el, teams: int, bias: int)` gắn dòng chính; `s4b_berth_roster_bind(e: el)` gắn dòng phụ; `s4b_berth_roster_tick()` nhận giờ địa phương từ `sys/util` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

| Tham số | Mặc định | Miền |
|---|---|---|
| `teams` Số nhóm | 5 | 2–8 |
| `bias` Bù nhóm | 0 | 0–7 |


## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Vòng trực bến</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#f1dd89;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">NHOM 1/5</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s4b_berth_roster_setup, s4b_berth_roster_bind, s4b_berth_roster_tick } from "clock/s4b-berth-roster";
function init() { s4b_berth_roster_setup(#result, 5, 0); s4b_berth_roster_bind(#details); s4b_berth_roster_tick(); }
function update(dt: time) { s4b_berth_roster_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s4b-berth-roster.dom`. Không cần mạng hay tài nguyên ngoài gói.

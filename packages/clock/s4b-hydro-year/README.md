# clock/s4b-hydro-year 0.1.0

Năm thuỷ văn được gọi theo năm kết thúc của chu kỳ bắt đầu tháng đặt trước. Nếu bắt đầu tháng Một, năm hiển thị chính là năm lịch.

## API

`s4b_hydro_year_setup(e: el, monthbound: int)` gắn dòng chính; `s4b_hydro_year_bind(e: el)` gắn dòng phụ; `s4b_hydro_year_tick()` nhận giờ địa phương từ `sys/util` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

| Tham số | Mặc định | Miền |
|---|---|---|
| `monthbound` Tháng mở năm | 10 | 1–12 |


## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Năm thuỷ văn</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#bfe9c2;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">NAM NUOC 2027</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s4b_hydro_year_setup, s4b_hydro_year_bind, s4b_hydro_year_tick } from "clock/s4b-hydro-year";
function init() { s4b_hydro_year_setup(#result, 10); s4b_hydro_year_bind(#details); s4b_hydro_year_tick(); }
function update(dt: time) { s4b_hydro_year_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s4b-hydro-year.dom`. Không cần mạng hay tài nguyên ngoài gói.

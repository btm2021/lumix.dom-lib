# clock/s4b-deployment-days 0.1.0

Hiện số ngày lịch kể từ mốc triển khai nhập tay theo YYYYMMDD. Ngày trước mốc hiển thị số âm; không liên quan thời điểm bật card.

## API

`s4b_deployment_days_setup(e: el, anchordate: int)` gắn dòng chính; `s4b_deployment_days_bind(e: el)` gắn dòng phụ; `s4b_deployment_days_tick()` nhận giờ địa phương từ `sys/util` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

| Tham số | Mặc định | Miền |
|---|---|---|
| `anchordate` Ngày gốc YYYYMMDD | 20261201 | 19000101–20991231 |


## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Số ngày triển khai</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#f1dd89;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">16 NGAY TU MOC</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s4b_deployment_days_setup, s4b_deployment_days_bind, s4b_deployment_days_tick } from "clock/s4b-deployment-days";
function init() { s4b_deployment_days_setup(#result, 20261201); s4b_deployment_days_bind(#details); s4b_deployment_days_tick(); }
function update(dt: time) { s4b_deployment_days_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s4b-deployment-days.dom`. Không cần mạng hay tài nguyên ngoài gói.

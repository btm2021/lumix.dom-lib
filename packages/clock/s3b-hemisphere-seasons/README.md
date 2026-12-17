# clock/s3b-hemisphere-seasons 0.1.0

Giờ địa phương đi cùng mùa theo nhóm tháng khí tượng quy ước: Bắc bán cầu dùng tháng 3–5 là xuân, Nam bán cầu đảo mùa. Không dự đoán thời tiết.

## API

`s3b_hemisphere_seasons_setup(e: el, south: int)` gắn dòng chính; `s3b_hemisphere_seasons_bind(e: el)` gắn dòng phụ; `s3b_hemisphere_seasons_tick()` nhận giờ địa phương từ `sys/clock` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

| Tham số | Mặc định | Miền |
|---|---|---|
| `south` Nam bán cầu | 0 | 0–1 |


## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Mùa trong năm</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#dbedac;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">MUA DONG</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s3b_hemisphere_seasons_setup, s3b_hemisphere_seasons_bind, s3b_hemisphere_seasons_tick } from "clock/s3b-hemisphere-seasons";
function init() { s3b_hemisphere_seasons_setup(#result, 0); s3b_hemisphere_seasons_bind(#details); s3b_hemisphere_seasons_tick(); }
function update(dt: time) { s3b_hemisphere_seasons_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s3b-hemisphere-seasons.dom`. Không cần mạng hay tài nguyên ngoài gói.

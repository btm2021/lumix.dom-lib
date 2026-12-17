# clock/s3b-nautical-watches 0.1.0

Hiện giờ bản địa và tên ca trực. Ca dài bốn tiếng, riêng giai đoạn 16–20 chia thành hai ca ngắn hai tiếng.

## API

`s3b_nautical_watches_setup(e: el)` gắn dòng chính; `s3b_nautical_watches_bind(e: el)` gắn dòng phụ; `s3b_nautical_watches_tick()` nhận giờ địa phương từ `sys/clock` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Ca trực hàng hải</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#f1dd89;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">CA 08-12</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s3b_nautical_watches_setup, s3b_nautical_watches_bind, s3b_nautical_watches_tick } from "clock/s3b-nautical-watches";
function init() { s3b_nautical_watches_setup(#result); s3b_nautical_watches_bind(#details); s3b_nautical_watches_tick(); }
function update(dt: time) { s3b_nautical_watches_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s3b-nautical-watches.dom`. Không cần mạng hay tài nguyên ngoài gói.

# clock/s4b-survey-runtime 0.1.0

Hiện thời gian từ giờ bắt đầu lượt khảo sát hôm nay. Trước mốc hiển thị 00:00:00, không kéo lượt hôm qua qua ngày mới.

## API

`s4b_survey_runtime_setup(e: el, surveymin: int)` gắn dòng chính; `s4b_survey_runtime_bind(e: el)` gắn dòng phụ; `s4b_survey_runtime_tick()` nhận giờ địa phương từ `sys/util` và không sửa chữ khi giờ/giây chưa đổi. Giờ lỗi hiện `--:--:--`. Dùng hộp đủ rộng với `max="24"` cho cả hai dòng.

| Tham số | Mặc định | Miền |
|---|---|---|
| `surveymin` Phút bắt đầu | 463 | 0–1439 |


## Ví dụ

```html
<scene size="192x64">
<div rect="12,0,168,2" style="background:#153448"></div>
<div rect="10,4,172,13"><text id="caption" style="font-family:pixel8;color:#9acccc;text-align:center">Từ mốc khảo sát</text></div>
<div rect="6,17,180,26"><text id="result" max="24" style="font-family:pixel16;color:#b6dbc3;text-align:center">00:00:00</text></div>
<div rect="4,46,184,13"><text id="details" max="24" style="font-family:pixel8;color:#ecf5d8;text-align:center">CARD 08:00:00</text></div>
<div rect="12,62,168,2" style="background:#153448"></div>
</scene>
<script>
import { s4b_survey_runtime_setup, s4b_survey_runtime_bind, s4b_survey_runtime_tick } from "clock/s4b-survey-runtime";
function init() { s4b_survey_runtime_setup(#result, 463); s4b_survey_runtime_bind(#details); s4b_survey_runtime_tick(); }
function update(dt: time) { s4b_survey_runtime_tick(); }
</script>
```

Cảnh thử: `packages/TESTS/scenes/clock-s4b-survey-runtime.dom`. Không cần mạng hay tài nguyên ngoài gói.

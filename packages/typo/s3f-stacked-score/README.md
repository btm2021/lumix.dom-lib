# Cụm chữ tỉ số
`typo/s3f-stacked-score@0.1.0` · DOM Script 2.0

Cặp ký tự bên ngoài chạm bảng sau khi cụm giữa đã vào chỗ. Gọi `_add` cho từng chữ theo thứ tự đọc, tối đa 12 ô chữ. Giữ khoảng trống dịch chuyển quanh hộp.

## API
- `s3f_stacked_score_add(e: el)`
- `s3f_stacked_score_setup(period: time)`, 2.400–12.000 ms; mặc định 4.200 ms.
- `s3f_stacked_score_step(dt: time)` mỗi khung.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #1a2341"></div><div rect="12,12,168,2" style="background: #94baff"></div><div rect="12,52,168,2" style="background: #94baff"></div><div rect="18,1,100,13"><text style="color: #94baff; font-family: pixel8; text-align: left">SIGNAL</text></div><div rect="146,1,34,13"><text style="color: #94baff; font-family: pixel8; text-align: left">LIVE</text></div><div rect="48,19,19,26"><text id="w0" max="30" style="color: #eef6ff; font-family: pixel16; text-align: center">S</text></div><div rect="67,19,19,26"><text id="w1" max="30" style="color: #eef6ff; font-family: pixel16; text-align: center">C</text></div><div rect="86,19,19,26"><text id="w2" max="30" style="color: #eef6ff; font-family: pixel16; text-align: center">O</text></div><div rect="105,19,19,26"><text id="w3" max="30" style="color: #eef6ff; font-family: pixel16; text-align: center">R</text></div><div rect="124,19,19,26"><text id="w4" max="30" style="color: #eef6ff; font-family: pixel16; text-align: center">E</text></div>
</scene>
<script>
import { s3f_stacked_score_add, s3f_stacked_score_setup, s3f_stacked_score_step } from "typo/s3f-stacked-score";
function init() { s3f_stacked_score_add(#w0); s3f_stacked_score_add(#w1); s3f_stacked_score_add(#w2); s3f_stacked_score_add(#w3); s3f_stacked_score_add(#w4); s3f_stacked_score_setup(4200ms); }
function update(dt: time) { s3f_stacked_score_step(dt); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/typo-s3f-stacked-score.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.

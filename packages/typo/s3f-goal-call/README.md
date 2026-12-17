# Gọi bàn thắng
`typo/s3f-goal-call@0.1.0` · DOM Script 2.0

Chữ gặp nhau, lùi theo nhịp hô rồi đứng yên trong đoạn giữ. Gọi `_add` cho từng chữ theo thứ tự đọc, tối đa 12 ô chữ. Giữ khoảng trống dịch chuyển quanh hộp.

## API
- `s3f_goal_call_add(e: el)`
- `s3f_goal_call_setup(period: time)`, 2.400–12.000 ms; mặc định 4.200 ms.
- `s3f_goal_call_step(dt: time)` mỗi khung.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #122d25"></div><div rect="12,12,168,2" style="background: #75efa7"></div><div rect="12,52,168,2" style="background: #75efa7"></div><div rect="18,1,100,13"><text style="color: #75efa7; font-family: pixel8; text-align: left">SIGNAL</text></div><div rect="146,1,34,13"><text style="color: #75efa7; font-family: pixel8; text-align: left">LIVE</text></div><div rect="58,19,19,26"><text id="w0" max="30" style="color: #e9fff4; font-family: pixel16; text-align: center">G</text></div><div rect="77,19,19,26"><text id="w1" max="30" style="color: #e9fff4; font-family: pixel16; text-align: center">O</text></div><div rect="96,19,19,26"><text id="w2" max="30" style="color: #e9fff4; font-family: pixel16; text-align: center">A</text></div><div rect="115,19,19,26"><text id="w3" max="30" style="color: #e9fff4; font-family: pixel16; text-align: center">L</text></div>
</scene>
<script>
import { s3f_goal_call_add, s3f_goal_call_setup, s3f_goal_call_step } from "typo/s3f-goal-call";
function init() { s3f_goal_call_add(#w0); s3f_goal_call_add(#w1); s3f_goal_call_add(#w2); s3f_goal_call_add(#w3); s3f_goal_call_setup(4200ms); }
function update(dt: time) { s3f_goal_call_step(dt); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/typo-s3f-goal-call.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.

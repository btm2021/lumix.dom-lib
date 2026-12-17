# Chữ đồng bộ tủ chuyển mạch
`typo/s4f-switchboard-sync@0.1.0` · DOM Script 2.0

Nhóm giữa đứng trước, mép theo sau và làm rõ trạng thái ngang hàng. Gọi `_add` cho từng chữ theo thứ tự đọc, tối đa 12 ô chữ. Giữ khoảng trống dịch chuyển quanh hộp.

## API
- `s4f_switchboard_sync_add(e: el)`
- `s4f_switchboard_sync_setup(period: time)`, 2.400–12.000 ms; mặc định 4.200 ms.
- `s4f_switchboard_sync_step(dt: time)` mỗi khung.

## Ví dụ 192 × 64
```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #192538"></div><div rect="12,12,168,2" style="background: #a1cdff"></div><div rect="12,52,168,2" style="background: #a1cdff"></div><div rect="18,1,100,13"><text style="color: #a1cdff; font-family: pixel8; text-align: left">SIGNAL</text></div><div rect="146,1,34,13"><text style="color: #a1cdff; font-family: pixel8; text-align: left">LIVE</text></div><div rect="58,19,19,26"><text id="w0" max="30" style="color: #eef9ff; font-family: pixel16; text-align: center">S</text></div><div rect="77,19,19,26"><text id="w1" max="30" style="color: #eef9ff; font-family: pixel16; text-align: center">Y</text></div><div rect="96,19,19,26"><text id="w2" max="30" style="color: #eef9ff; font-family: pixel16; text-align: center">N</text></div><div rect="115,19,19,26"><text id="w3" max="30" style="color: #eef9ff; font-family: pixel16; text-align: center">C</text></div>
</scene>
<script>
import { s4f_switchboard_sync_add, s4f_switchboard_sync_setup, s4f_switchboard_sync_step } from "typo/s4f-switchboard-sync";
function init() { s4f_switchboard_sync_add(#w0); s4f_switchboard_sync_add(#w1); s4f_switchboard_sync_add(#w2); s4f_switchboard_sync_add(#w3); s4f_switchboard_sync_setup(4200ms); }
function update(dt: time) { s4f_switchboard_sync_step(dt); }
</script>
```

## Kiểm tra
Cảnh gốc: `packages/TESTS/scenes/typo-s4f-switchboard-sync.dom`. Ảnh được chụp từ đúng cảnh này bằng compiler và runtime của devkit, không phải ảnh chụp card thật.

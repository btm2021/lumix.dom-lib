# typo/scan-bar 0.1.0

Vệt sáng quét: một dải mờ chạy ngang sau chữ (highlight), hiện êm ở đầu và tan êm ở cuối, nghỉ rồi lặp.

Dùng: đặt một `<div>` có `background` ngay trước chữ trong cây (để nằm dưới chữ); `scanbar_setup(#thanh, span, ms, pausems, peak)` một lần ở `init()`, `scanbar_step(dt)` ở `update()`.

## Ví dụ

```
<scene size="192x64">
<div id="bar" rect="40,18,24,14" style="background: #40a0ff"></div>
<div id="a" rect="0,21,192,8"><text id="t1" style="text-align: center">SIEU KHUYEN MAI</text></div>
</scene>
<script>
import { scanbar_setup, scanbar_step } from "typo/scan-bar";
function init() { scanbar_setup(#bar, 112, 1500ms, 1200ms, 130); }
function update(dt: time) { scanbar_step(dt); }
</script>
```

## Tham số

| Tham số | Mặc định | Khoảng | Ý nghĩa |
|---|---|---|---|
| `e` | — | phần tử | thanh sáng (div có nền); x là điểm bắt đầu, w là bề rộng |
| `span` | — | px | quãng chạy (mép phải thanh dừng ở x + span) |
| `ms` | 1500 ms | 300..20000 | một lượt quét |
| `pausems` | 1200 ms | 0..60000 | nghỉ giữa hai lượt |
| `peak` | 110 | 20..255 | độ đậm ở giữa (alpha) |

Nhẹ: không cấp phát, chỉ ghi vài thuộc tính mỗi khung.

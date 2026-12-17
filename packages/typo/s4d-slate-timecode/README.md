# typo/s4d-slate-timecode 0.1.0

Mốc thời gian quét theo cụm chữ; vùng đang chọn hạ nhẹ như chỉ thị slate rồi trở về đường cơ sở.

## API

- `s4d_slate_timecode_add(e: el)`
- `s4d_slate_timecode_setup(period: time, strength: int)`
- `s4d_slate_timecode_step(dt: time)`

- Chu kỳ (ms): mặc định 6200; 2600…14000.
- Biên độ (px): mặc định 7; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_slate_timecode_add, s4d_slate_timecode_setup, s4d_slate_timecode_step } from "typo/s4d-slate-timecode";
function init() {
  s4d_slate_timecode_add(#l0);
  s4d_slate_timecode_add(#l1);
  s4d_slate_timecode_add(#l2);
  s4d_slate_timecode_add(#l3);
  s4d_slate_timecode_add(#l4);
  s4d_slate_timecode_add(#l5);
  s4d_slate_timecode_setup(6200ms, 7);
}
function update(dt: time) { s4d_slate_timecode_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-slate-timecode.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.

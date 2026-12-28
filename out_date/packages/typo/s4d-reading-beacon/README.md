# typo/s4d-reading-beacon 0.1.0

Vệt đọc chạy qua từ, ký tự lân cận có độ sáng trung gian. Chữ giữ nguyên tọa độ, dùng được ở hộp rộng sát chữ.

## API

- `s4d_reading_beacon_add(e: el)`
- `s4d_reading_beacon_setup(period: time, strength: int)`
- `s4d_reading_beacon_step(dt: time)`

- Chu kỳ (ms): mặc định 6700; 2600…14000.
- Biên độ (px): mặc định 5; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_reading_beacon_add, s4d_reading_beacon_setup, s4d_reading_beacon_step } from "typo/s4d-reading-beacon";
function init() {
  s4d_reading_beacon_add(#l0);
  s4d_reading_beacon_add(#l1);
  s4d_reading_beacon_add(#l2);
  s4d_reading_beacon_add(#l3);
  s4d_reading_beacon_add(#l4);
  s4d_reading_beacon_add(#l5);
  s4d_reading_beacon_add(#l6);
  s4d_reading_beacon_setup(6700ms, 5);
}
function update(dt: time) { s4d_reading_beacon_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-reading-beacon.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.

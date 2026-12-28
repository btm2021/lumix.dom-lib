# typo/s4d-archival-fade 0.1.0

Dòng chữ hồ sơ đổi độ sáng theo một cửa sổ chuyển tiếp rộng, chữ không xê dịch. Hợp màn tra cứu với không gian hẹp.

## API

- `s4d_archival_fade_add(e: el)`
- `s4d_archival_fade_setup(period: time, strength: int)`
- `s4d_archival_fade_step(dt: time)`

- Chu kỳ (ms): mặc định 6900; 2600…14000.
- Biên độ (px): mặc định 5; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_archival_fade_add, s4d_archival_fade_setup, s4d_archival_fade_step } from "typo/s4d-archival-fade";
function init() {
  s4d_archival_fade_add(#l0);
  s4d_archival_fade_add(#l1);
  s4d_archival_fade_add(#l2);
  s4d_archival_fade_add(#l3);
  s4d_archival_fade_add(#l4);
  s4d_archival_fade_add(#l5);
  s4d_archival_fade_add(#l6);
  s4d_archival_fade_setup(6900ms, 5);
}
function update(dt: time) { s4d_archival_fade_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-archival-fade.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.

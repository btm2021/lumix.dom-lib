# typo/s3d-punchline 0.1.0

Ký tự lần lượt hạ xuống một nhịp như màn hình dập chữ, dừng ngắn rồi hồi lại có giới hạn. Hợp dòng tiêu đề ngắn.

## API

- `s3d_punchline_add(e: el)`
- `s3d_punchline_setup(period: time, strength: int)`
- `s3d_punchline_step(dt: time)`

- Chu kỳ (ms): mặc định 5100; 2600…14000.
- Biên độ (px): mặc định 8; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s3d_punchline_add, s3d_punchline_setup, s3d_punchline_step } from "typo/s3d-punchline";
function init() {
  s3d_punchline_add(#l0);
  s3d_punchline_add(#l1);
  s3d_punchline_add(#l2);
  s3d_punchline_add(#l3);
  s3d_punchline_add(#l4);
  s3d_punchline_setup(5100ms, 8);
}
function update(dt: time) { s3d_punchline_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s3d-punchline.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.

# typo/s3d-counterweight 0.1.0

Dòng chữ nghiêng theo đòn đối trọng, chữ sát trục gần như không dịch. Màu chỉ nhấn ở đầu đòn cao hơn.

## API

- `s3d_counterweight_add(e: el)`
- `s3d_counterweight_setup(period: time, strength: int)`
- `s3d_counterweight_step(dt: time)`

- Chu kỳ (ms): mặc định 8200; 2600…14000.
- Biên độ (px): mặc định 8; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s3d_counterweight_add, s3d_counterweight_setup, s3d_counterweight_step } from "typo/s3d-counterweight";
function init() {
  s3d_counterweight_add(#l0);
  s3d_counterweight_add(#l1);
  s3d_counterweight_add(#l2);
  s3d_counterweight_add(#l3);
  s3d_counterweight_add(#l4);
  s3d_counterweight_setup(8200ms, 8);
}
function update(dt: time) { s3d_counterweight_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s3d-counterweight.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.

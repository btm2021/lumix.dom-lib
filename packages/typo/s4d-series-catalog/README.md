# typo/s4d-series-catalog 0.1.0

Ba cụm chữ giữ vị trí cơ sở và nhích theo pha thông tin. Ký tự không đổi, để nội dung dễ đọc trên bảng danh mục.

## API

- `s4d_series_catalog_add(e: el)`
- `s4d_series_catalog_setup(period: time, strength: int)`
- `s4d_series_catalog_step(dt: time)`

- Chu kỳ (ms): mặc định 7900; 2600…14000.
- Biên độ (px): mặc định 6; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_series_catalog_add, s4d_series_catalog_setup, s4d_series_catalog_step } from "typo/s4d-series-catalog";
function init() {
  s4d_series_catalog_add(#l0);
  s4d_series_catalog_add(#l1);
  s4d_series_catalog_add(#l2);
  s4d_series_catalog_add(#l3);
  s4d_series_catalog_add(#l4);
  s4d_series_catalog_add(#l5);
  s4d_series_catalog_add(#l6);
  s4d_series_catalog_setup(7900ms, 6);
}
function update(dt: time) { s4d_series_catalog_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-series-catalog.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.

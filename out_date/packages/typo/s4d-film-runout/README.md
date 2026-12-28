# typo/s4d-film-runout 0.1.0

Tín hiệu cuối cuộn phim tác động từng chữ, nhấc nhanh và hồi dịu theo nhịp. Chèn giao diện trước dòng hết phim.

## API

- `s4d_film_runout_add(e: el)`
- `s4d_film_runout_setup(period: time, strength: int)`
- `s4d_film_runout_step(dt: time)`

- Chu kỳ (ms): mặc định 7800; 2600…14000.
- Biên độ (px): mặc định 7; 2…10.

## Cách ghép vào cảnh

```html
<script>
import { s4d_film_runout_add, s4d_film_runout_setup, s4d_film_runout_step } from "typo/s4d-film-runout";
function init() {
  s4d_film_runout_add(#l0);
  s4d_film_runout_add(#l1);
  s4d_film_runout_add(#l2);
  s4d_film_runout_add(#l3);
  s4d_film_runout_add(#l4);
  s4d_film_runout_add(#l5);
  s4d_film_runout_setup(7800ms, 7);
}
function update(dt: time) { s4d_film_runout_step(dt); }
</script>
```

## Kiểm trên card

Tối đa 18 tay nắm chữ, từng ký tự hoặc từ. Hiệu ứng ghi vị trí, màu hoặc độ trong suốt của chữ; không phối CSS track trên cùng thuộc tính. Cảnh mẫu chừa lề để chuyển động không chạm cạnh.

Cảnh thử: `packages/TESTS/scenes/typo-s4d-film-runout.dom`. Ảnh tạo từ đúng cảnh này bằng devkit.

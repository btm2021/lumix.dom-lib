# TÀN LỬA · typo/s4a-foundry-spark-word

Mỗi lúc chỉ hai chữ thay nhiệt; điểm nóng nhảy theo dãy xác định, không dùng ngẫu nhiên.

## API

`s4a_foundry_spark_word_add(e: el)` tối đa 20 phần tử, khai theo thứ tự đọc. `s4a_foundry_spark_word_setup(basev, accentv, timev)` và `s4a_foundry_spark_word_step(dt)`. Để trống khoảng 8 px cho chuyển động, tránh chạy CSS cùng thuộc tính.

## Cảnh dùng mẫu

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #150d13"></div>
<div rect="12,5,28,2" style="background: #a05a46"></div>
<div rect="151,55,28,2" style="background: #a05a46"></div>
<div rect="6,43,180,14"><text style="font-family: pixel8; text-align: center; color: #f4a770">LÒ RÓT THỬ</text></div>
<div rect="19,14,22,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #a05a46">T</text></div>
<div rect="41,14,22,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #a05a46">À</text></div>
<div rect="63,14,22,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #a05a46">N</text></div>
<div rect="107,14,22,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #a05a46">L</text></div>
<div rect="129,14,22,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #a05a46">Ử</text></div>
<div rect="151,14,22,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #a05a46">A</text></div>
</scene>
<script>
import { s4a_foundry_spark_word_add, s4a_foundry_spark_word_setup, s4a_foundry_spark_word_step } from "typo/s4a-foundry-spark-word";
function init() {
  s4a_foundry_spark_word_add(#l0);
  s4a_foundry_spark_word_add(#l1);
  s4a_foundry_spark_word_add(#l2);
  s4a_foundry_spark_word_add(#l3);
  s4a_foundry_spark_word_add(#l4);
  s4a_foundry_spark_word_add(#l5);
  s4a_foundry_spark_word_setup(#a05a46, #fbe3a9, 6400ms);
}
function update(dt: time) { s4a_foundry_spark_word_step(dt); }
</script>
```

## Phạm vi đã thử

Cảnh `packages/TESTS/scenes/typo-s4a-foundry-spark-word.dom`, K3 192 × 64. Không suy ra tốc độ vật lý hay bảng lớn từ preview.

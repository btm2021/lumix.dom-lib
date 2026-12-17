# typo/book-fold 0.1.0

Dòng chữ khép về gáy sách ở tâm, hai mép vòng lên rồi mở lại. Các ký tự được làm mờ trước khi chồng lên nhau.

## API

- `bookfold_add(e: el)`
- `bookfold_setup(periodIn: time, distanceIn: int)`
- `bookfold_step(dt: time)`

Trong `init()`, gọi `bookfold_add` theo thứ tự đọc rồi `bookfold_setup`. Trong `update(dt)`, gọi `bookfold_step(dt)` một lần mỗi khung. Đặt các chữ rời, chừa mép trên bằng độ cao nếp gấp. Hai cánh cùng khép, không phải chạy chữ. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `y`, `alpha`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `6300` | 4200–16000 | Chu kỳ (ms) |
| `distance` | `9` | 2–12 | Biên độ (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #1d0c16"></div>
<div id="rl" rect="7,52,20,1" style="background: #f5ab58"></div>
<div id="rr" rect="165,52,20,1" style="background: #f5ab58"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #f5ab58">Góc đọc cuối tuần</text></div>
<div rect="36,13,16,26"><text id="l0" style="font-family: pixel16; text-align: center; color: #ffb8aa">N</text></div>
<div rect="51,13,16,26"><text id="l1" style="font-family: pixel16; text-align: center; color: #ffb8aa">H</text></div>
<div rect="66,13,16,26"><text id="l2" style="font-family: pixel16; text-align: center; color: #ffb8aa">À</text></div>
<div rect="94,13,16,26"><text id="l3" style="font-family: pixel16; text-align: center; color: #ffb8aa">S</text></div>
<div rect="109,13,16,26"><text id="l4" style="font-family: pixel16; text-align: center; color: #ffb8aa">Á</text></div>
<div rect="124,13,16,26"><text id="l5" style="font-family: pixel16; text-align: center; color: #ffb8aa">C</text></div>
<div rect="139,13,16,26"><text id="l6" style="font-family: pixel16; text-align: center; color: #ffb8aa">H</text></div>
</scene>
<script seed="37">
import { bookfold_add, bookfold_setup, bookfold_step } from "typo/book-fold";
function init() {
  bookfold_add(#l0);
  bookfold_add(#l1);
  bookfold_add(#l2);
  bookfold_add(#l3);
  bookfold_add(#l4);
  bookfold_add(#l5);
  bookfold_add(#l6);
  bookfold_setup(6300ms, 9);
}
function update(dt: time) {
  bookfold_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-book-fold.dom](../../TESTS/scenes/typo-book-fold.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/book-fold`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.

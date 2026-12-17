# typo/s3a-street-shear 0.1.0

Dải nghiêng đi theo dòng chữ như nhìn qua kính kéo, đầu và cuối giữ ổn định khi các chữ giữa dạt nhẹ.

## API

- `s3a_street_shear_add(e: el)`: đăng ký tối đa 20 phần tử chữ theo thứ tự đọc; mỗi chữ phải có vùng di chuyển riêng.
- `s3a_street_shear_setup(base: color, accent: color, period: time)` và `s3a_street_shear_step(dt: time)`.

Không cùng lúc dùng track CSS để điều khiển x, y, alpha hoặc color của một phần tử do gói đang chạy.

## Ví dụ dùng trong cảnh

```html
<scene size="192x64">
<div rect="0,0,192,64" style="background: #151008"></div>
<div rect="14,48,15,2" style="background: #b3aa77"></div>
<div rect="163,48,15,2" style="background: #b3aa77"></div>
<div rect="4,45,184,13"><text style="font-family: pixel8; text-align: center; color: #b3aa77">LỘ TRÌNH ĐỀ XUẤT</text></div>
<div rect="29,15,19,26"><text id="g0" style="font-family: pixel16; color: #b3aa77; text-align: center">P</text></div>
<div rect="48,15,19,26"><text id="g1" style="font-family: pixel16; color: #b3aa77; text-align: center">H</text></div>
<div rect="67,15,19,26"><text id="g2" style="font-family: pixel16; color: #b3aa77; text-align: center">Ố</text></div>
<div rect="105,15,19,26"><text id="g3" style="font-family: pixel16; color: #b3aa77; text-align: center">Đ</text></div>
<div rect="124,15,19,26"><text id="g4" style="font-family: pixel16; color: #b3aa77; text-align: center">Ê</text></div>
<div rect="143,15,19,26"><text id="g5" style="font-family: pixel16; color: #b3aa77; text-align: center">M</text></div>
</scene>
<script>
import { s3a_street_shear_add, s3a_street_shear_setup, s3a_street_shear_step } from "typo/s3a-street-shear";
function init() {
  s3a_street_shear_add(#g0);
  s3a_street_shear_add(#g1);
  s3a_street_shear_add(#g2);
  s3a_street_shear_add(#g3);
  s3a_street_shear_add(#g4);
  s3a_street_shear_add(#g5);
  s3a_street_shear_setup(#b3aa77, #fff2ad, 9500ms);
}
function update(dt: time) { s3a_street_shear_step(dt); }
</script>
```

## Kiểm tra

Cảnh K3 192 × 64: `packages/TESTS/scenes/typo-s3a-street-shear.dom`. Hai lần chạy cùng đầu vào cho kết quả xác định; không có suy luận về FPS phần cứng từ ảnh preview.

# Chữ treo hướng rẽ

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển mũi chỉ phía bên. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Chữ chẵn và lẻ đổi độ cao lệch, như biển treo trên dây. Tên khu nằm trên một đường nền cố định.

## Tích hợp

~~~dom
<script>
import { s4e_suspended_arrow_glyphs_add, s4e_suspended_arrow_glyphs_setup, s4e_suspended_arrow_glyphs_step } from "typo/s4e-suspended-arrow-glyphs";
function init() {
  s4e_suspended_arrow_glyphs_add(#glyph0);
  s4e_suspended_arrow_glyphs_add(#glyph1);
  s4e_suspended_arrow_glyphs_add(#glyph3);
  s4e_suspended_arrow_glyphs_add(#glyph4);
  s4e_suspended_arrow_glyphs_add(#glyph5);
  s4e_suspended_arrow_glyphs_add(#glyph6);
  s4e_suspended_arrow_glyphs_setup(#88b5be, #f4c89d, 4820ms);
}
function update(dt: time) { s4e_suspended_arrow_glyphs_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-suspended-arrow-glyphs.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-suspended-arrow-glyphs.

# Chữ ô kính co nhẹ

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển sảnh kính và tầng thương mại. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Các ký tự chẵn/lẻ lướt ngang đối chiều rồi trở về, dùng được ở sảnh đông người vì không bùng sáng toàn màn.

## Tích hợp

~~~dom
<script>
import { s4e_glass_corner_squeeze_add, s4e_glass_corner_squeeze_setup, s4e_glass_corner_squeeze_step } from "typo/s4e-glass-corner-squeeze";
function init() {
  s4e_glass_corner_squeeze_add(#glyph0);
  s4e_glass_corner_squeeze_add(#glyph1);
  s4e_glass_corner_squeeze_add(#glyph2);
  s4e_glass_corner_squeeze_add(#glyph3);
  s4e_glass_corner_squeeze_add(#glyph5);
  s4e_glass_corner_squeeze_setup(#93bdb6, #e5c593, 4570ms);
}
function update(dt: time) { s4e_glass_corner_squeeze_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-glass-corner-squeeze.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-glass-corner-squeeze.

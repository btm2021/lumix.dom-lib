# Chữ cân cột chỉ

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển cho quầy có cột và mái. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Khoảng giữa bất động, khoảng cách tăng nhẹ về hai đầu. Hợp cho bảng hiệu có ít ký tự và độ rộng nhỏ.

## Tích hợp

~~~dom
<script>
import { s4e_guide_post_spacing_add, s4e_guide_post_spacing_setup, s4e_guide_post_spacing_step } from "typo/s4e-guide-post-spacing";
function init() {
  s4e_guide_post_spacing_add(#glyph0);
  s4e_guide_post_spacing_add(#glyph1);
  s4e_guide_post_spacing_add(#glyph2);
  s4e_guide_post_spacing_add(#glyph4);
  s4e_guide_post_spacing_setup(#9cb9bb, #dec899, 4120ms);
}
function update(dt: time) { s4e_guide_post_spacing_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-guide-post-spacing.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-guide-post-spacing.

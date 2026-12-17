# Chữ ngã hẻm

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển chỉ hẻm nhỏ. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Hai nửa chữ tách xa ở mép nhưng các ký tự gần giữa chỉ chuyển một ít. Hợp tên hẻm hoặc địa chỉ ngắn.

## Tích hợp

~~~dom
<script>
import { s4e_alley_cross_sign_add, s4e_alley_cross_sign_setup, s4e_alley_cross_sign_step } from "typo/s4e-alley-cross-sign";
function init() {
  s4e_alley_cross_sign_add(#glyph0);
  s4e_alley_cross_sign_add(#glyph1);
  s4e_alley_cross_sign_add(#glyph2);
  s4e_alley_cross_sign_add(#glyph4);
  s4e_alley_cross_sign_add(#glyph5);
  s4e_alley_cross_sign_setup(#9da5c4, #c5e0bb, 4610ms);
}
function update(dt: time) { s4e_alley_cross_sign_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-alley-cross-sign.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-alley-cross-sign.

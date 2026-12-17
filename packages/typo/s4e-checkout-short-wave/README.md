# Chữ quầy trả tiền

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển thanh toán hoặc bàn tiếp nhận. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Nhóm ký tự thay đổi sắc và nhích dọc, không làm biến mất lời chỉ thanh toán. Không đổi số giỏ hàng.

## Tích hợp

~~~dom
<script>
import { s4e_checkout_short_wave_add, s4e_checkout_short_wave_setup, s4e_checkout_short_wave_step } from "typo/s4e-checkout-short-wave";
function init() {
  s4e_checkout_short_wave_add(#glyph0);
  s4e_checkout_short_wave_add(#glyph1);
  s4e_checkout_short_wave_add(#glyph2);
  s4e_checkout_short_wave_add(#glyph4);
  s4e_checkout_short_wave_add(#glyph5);
  s4e_checkout_short_wave_add(#glyph6);
  s4e_checkout_short_wave_add(#glyph7);
  s4e_checkout_short_wave_setup(#b0afc3, #f1bf85, 3910ms);
}
function update(dt: time) { s4e_checkout_short_wave_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-checkout-short-wave.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-checkout-short-wave.

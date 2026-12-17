# Chữ chuyển tuyến

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển bến chuyển hướng. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Vệt sáng chuyền giữa các chữ với độ trễ khác nhau. Phù hợp cho tên bến hay lối đổi tuyến, không ghi thời gian chạy xe.

## Tích hợp

~~~dom
<script>
import { s4e_rail_transfer_echo_add, s4e_rail_transfer_echo_setup, s4e_rail_transfer_echo_step } from "typo/s4e-rail-transfer-echo";
function init() {
  s4e_rail_transfer_echo_add(#glyph0);
  s4e_rail_transfer_echo_add(#glyph1);
  s4e_rail_transfer_echo_add(#glyph2);
  s4e_rail_transfer_echo_add(#glyph4);
  s4e_rail_transfer_echo_add(#glyph5);
  s4e_rail_transfer_echo_add(#glyph6);
  s4e_rail_transfer_echo_add(#glyph7);
  s4e_rail_transfer_echo_add(#glyph8);
  s4e_rail_transfer_echo_setup(#a5aff0, #f1d5ac, 4390ms);
}
function update(dt: time) { s4e_rail_transfer_echo_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-rail-transfer-echo.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-rail-transfer-echo.

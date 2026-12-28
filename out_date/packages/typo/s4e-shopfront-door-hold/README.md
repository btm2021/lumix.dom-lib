# Chữ giữ cửa

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển lối vào cửa cuốn. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Hai nửa tiến vào rồi thoát ra từ cung nông. Dùng cho cửa mở; tránh đoạn dài vì hiệu ứng dành cho tiêu đề.

## Tích hợp

~~~dom
<script>
import { s4e_shopfront_door_hold_add, s4e_shopfront_door_hold_setup, s4e_shopfront_door_hold_step } from "typo/s4e-shopfront-door-hold";
function init() {
  s4e_shopfront_door_hold_add(#glyph0);
  s4e_shopfront_door_hold_add(#glyph1);
  s4e_shopfront_door_hold_add(#glyph2);
  s4e_shopfront_door_hold_add(#glyph4);
  s4e_shopfront_door_hold_add(#glyph5);
  s4e_shopfront_door_hold_setup(#d3a4b7, #f4cd9c, 5170ms);
}
function update(dt: time) { s4e_shopfront_door_hold_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-shopfront-door-hold.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-shopfront-door-hold.

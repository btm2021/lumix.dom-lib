# Chữ lật trạm

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** bảng trạm xe và số điểm dừng. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Chữ lần lượt trượt xuống rồi ổn định khi điểm lật đi qua. Chữ không thay giá trị, chỉ khác vị trí và độ sáng.

## Tích hợp

~~~dom
<script>
import { s4e_flap_ribbon_stops_add, s4e_flap_ribbon_stops_setup, s4e_flap_ribbon_stops_step } from "typo/s4e-flap-ribbon-stops";
function init() {
  s4e_flap_ribbon_stops_add(#glyph0);
  s4e_flap_ribbon_stops_add(#glyph1);
  s4e_flap_ribbon_stops_add(#glyph2);
  s4e_flap_ribbon_stops_add(#glyph4);
  s4e_flap_ribbon_stops_add(#glyph5);
  s4e_flap_ribbon_stops_setup(#b5b3ae, #d8b57e, 4340ms);
}
function update(dt: time) { s4e_flap_ribbon_stops_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-flap-ribbon-stops.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-flap-ribbon-stops.

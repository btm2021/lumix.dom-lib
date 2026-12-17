# Chữ nấc lề

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển hướng qua phố. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Chữ lấy mép ngoài làm mốc và lên các nấc nhỏ có độ cao khác nhau. Phần cách từ đến lề vẫn dễ đọc.

## Tích hợp

~~~dom
<script>
import { s4e_curb_letter_steps_add, s4e_curb_letter_steps_setup, s4e_curb_letter_steps_step } from "typo/s4e-curb-letter-steps";
function init() {
  s4e_curb_letter_steps_add(#glyph0);
  s4e_curb_letter_steps_add(#glyph1);
  s4e_curb_letter_steps_add(#glyph3);
  s4e_curb_letter_steps_add(#glyph4);
  s4e_curb_letter_steps_setup(#b1bdc3, #e7b084, 3970ms);
}
function update(dt: time) { s4e_curb_letter_steps_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-curb-letter-steps.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-curb-letter-steps.

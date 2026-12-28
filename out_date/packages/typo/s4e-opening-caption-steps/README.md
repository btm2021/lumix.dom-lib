# Chữ hiện từng nấc

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển đón khách vào sảnh. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Từng cặp chữ ổn định trước, giữ tên đầy đủ, rồi lùi khi bắt đầu vòng mới. Chữ phụ giữ nguyên vị trí.

## Tích hợp

~~~dom
<script>
import { s4e_opening_caption_steps_add, s4e_opening_caption_steps_setup, s4e_opening_caption_steps_step } from "typo/s4e-opening-caption-steps";
function init() {
  s4e_opening_caption_steps_add(#glyph0);
  s4e_opening_caption_steps_add(#glyph1);
  s4e_opening_caption_steps_add(#glyph2);
  s4e_opening_caption_steps_add(#glyph4);
  s4e_opening_caption_steps_add(#glyph5);
  s4e_opening_caption_steps_add(#glyph6);
  s4e_opening_caption_steps_add(#glyph7);
  s4e_opening_caption_steps_add(#glyph8);
  s4e_opening_caption_steps_setup(#cfadb4, #eec99f, 5750ms);
}
function update(dt: time) { s4e_opening_caption_steps_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-opening-caption-steps.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-opening-caption-steps.

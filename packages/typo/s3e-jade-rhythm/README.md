# Nhịp lá ngọc

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** cửa hàng lá xanh và nông sản. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Nhấn đuôi ba ký tự rồi đảo hướng, giữ những chữ ngoài vệt ở độ đọc vừa phải.

## Tích hợp

~~~dom
<script>
import { s3e_jade_rhythm_add, s3e_jade_rhythm_setup, s3e_jade_rhythm_step } from "typo/s3e-jade-rhythm";
function init() {
  s3e_jade_rhythm_add(#glyph0);
  s3e_jade_rhythm_add(#glyph1);
  s3e_jade_rhythm_add(#glyph2);
  s3e_jade_rhythm_add(#glyph4);
  s3e_jade_rhythm_add(#glyph5);
  s3e_jade_rhythm_setup(#8bb697, #e3dea0, 4710ms);
}
function update(dt: time) { s3e_jade_rhythm_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s3e-jade-rhythm.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s3e-jade-rhythm.

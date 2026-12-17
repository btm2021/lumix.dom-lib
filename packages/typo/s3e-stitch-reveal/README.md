# Đường thêu nổi

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** gian thêu và cửa hàng vải. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Mũi chỉ sáng nâng từng ký tự, hai ký tự kề được nhấn nhẹ. Hãy gắn mỗi ký tự vào một phần tử riêng.

## Tích hợp

~~~dom
<script>
import { s3e_stitch_reveal_add, s3e_stitch_reveal_setup, s3e_stitch_reveal_step } from "typo/s3e-stitch-reveal";
function init() {
  s3e_stitch_reveal_add(#glyph0);
  s3e_stitch_reveal_add(#glyph1);
  s3e_stitch_reveal_add(#glyph3);
  s3e_stitch_reveal_add(#glyph4);
  s3e_stitch_reveal_add(#glyph5);
  s3e_stitch_reveal_add(#glyph6);
  s3e_stitch_reveal_setup(#ab9bd4, #f2bb9e, 3650ms);
}
function update(dt: time) { s3e_stitch_reveal_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s3e-stitch-reveal.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s3e-stitch-reveal.

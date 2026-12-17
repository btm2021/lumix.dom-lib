# Chữ hạt gạo

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển cơm nhà, gạo ngon và bếp. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Hàng chữ xếp xuống một đường ngang nông dọc theo nhịp hạt, rồi đi lên. Giữ độ đọc ngay khi có nhiều dấu tiếng Việt.

## Tích hợp

~~~dom
<script>
import { s3e_rice_sign_add, s3e_rice_sign_setup, s3e_rice_sign_step } from "typo/s3e-rice-sign";
function init() {
  s3e_rice_sign_add(#glyph0);
  s3e_rice_sign_add(#glyph1);
  s3e_rice_sign_add(#glyph2);
  s3e_rice_sign_add(#glyph4);
  s3e_rice_sign_add(#glyph5);
  s3e_rice_sign_add(#glyph6);
  s3e_rice_sign_setup(#b6c1a0, #f2d3a3, 5680ms);
}
function update(dt: time) { s3e_rice_sign_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s3e-rice-sign.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s3e-rice-sign.

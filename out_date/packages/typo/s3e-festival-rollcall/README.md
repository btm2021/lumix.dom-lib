# Điểm danh gian hội

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển tên khu hội chợ và lối vào. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Các cặp ký tự thay phiên vào vị trí điểm danh và kéo giãn nhẹ. Dùng với tên ngắn, tránh vượt 16 phần tử.

## Tích hợp

~~~dom
<script>
import { s3e_festival_rollcall_add, s3e_festival_rollcall_setup, s3e_festival_rollcall_step } from "typo/s3e-festival-rollcall";
function init() {
  s3e_festival_rollcall_add(#glyph0);
  s3e_festival_rollcall_add(#glyph1);
  s3e_festival_rollcall_add(#glyph2);
  s3e_festival_rollcall_add(#glyph4);
  s3e_festival_rollcall_add(#glyph5);
  s3e_festival_rollcall_add(#glyph6);
  s3e_festival_rollcall_setup(#df9ea2, #ffe1ac, 4230ms);
}
function update(dt: time) { s3e_festival_rollcall_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s3e-festival-rollcall.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s3e-festival-rollcall.

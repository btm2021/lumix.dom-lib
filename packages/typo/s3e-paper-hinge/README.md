# Nếp giấy mở

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** bảng đèn giấy ở lễ hội. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Hai phía mở ra như nếp giấy có bản lề. Tông chữ sáng nhất ở điểm uốn, không đổi nội dung.

## Tích hợp

~~~dom
<script>
import { s3e_paper_hinge_add, s3e_paper_hinge_setup, s3e_paper_hinge_step } from "typo/s3e-paper-hinge";
function init() {
  s3e_paper_hinge_add(#glyph0);
  s3e_paper_hinge_add(#glyph1);
  s3e_paper_hinge_add(#glyph2);
  s3e_paper_hinge_add(#glyph4);
  s3e_paper_hinge_add(#glyph5);
  s3e_paper_hinge_add(#glyph6);
  s3e_paper_hinge_add(#glyph7);
  s3e_paper_hinge_setup(#dc9eaf, #ffe3bc, 4420ms);
}
function update(dt: time) { s3e_paper_hinge_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s3e-paper-hinge.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s3e-paper-hinge.

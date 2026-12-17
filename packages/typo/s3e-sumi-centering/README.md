# Nét mực tìm tâm

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển trà thủ công. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Các ký tự tiến về giữa theo khoảng cách tới tâm. Khi hàng chữ nới ra, màu trở lại màu mực ban đầu.

## Tích hợp

~~~dom
<script>
import { s3e_sumi_centering_add, s3e_sumi_centering_setup, s3e_sumi_centering_step } from "typo/s3e-sumi-centering";
function init() {
  s3e_sumi_centering_add(#glyph0);
  s3e_sumi_centering_add(#glyph1);
  s3e_sumi_centering_add(#glyph2);
  s3e_sumi_centering_add(#glyph4);
  s3e_sumi_centering_add(#glyph5);
  s3e_sumi_centering_add(#glyph6);
  s3e_sumi_centering_setup(#93b59a, #f0d5a4, 3860ms);
}
function update(dt: time) { s3e_sumi_centering_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s3e-sumi-centering.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s3e-sumi-centering.

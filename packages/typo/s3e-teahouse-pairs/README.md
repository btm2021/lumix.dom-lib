# Đôi nhịp quán trà

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển hai cụm chữ, tên nhãn và món chính. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Cụm trái và phải đổi vai sáng, mỗi cụm dịch vài điểm. Tách chữ ở khoảng trắng để làm rõ hai nhịp đối đáp.

## Tích hợp

~~~dom
<script>
import { s3e_teahouse_pairs_add, s3e_teahouse_pairs_setup, s3e_teahouse_pairs_step } from "typo/s3e-teahouse-pairs";
function init() {
  s3e_teahouse_pairs_add(#glyph0);
  s3e_teahouse_pairs_add(#glyph1);
  s3e_teahouse_pairs_add(#glyph2);
  s3e_teahouse_pairs_add(#glyph4);
  s3e_teahouse_pairs_add(#glyph5);
  s3e_teahouse_pairs_add(#glyph6);
  s3e_teahouse_pairs_setup(#b2a6cf, #f4cfa0, 5080ms);
}
function update(dt: time) { s3e_teahouse_pairs_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s3e-teahouse-pairs.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s3e-teahouse-pairs.

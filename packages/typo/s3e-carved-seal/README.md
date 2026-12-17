# Triện khắc chữ

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** quầy thủ công và biển quà gỗ. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Từng chữ lún rồi bật lại, chuyển màu ngắn như dấu triện vừa đóng. Phù hợp cho chữ vài ký tự, không hợp đoạn dài.

## Tích hợp

~~~dom
<script>
import { s3e_carved_seal_add, s3e_carved_seal_setup, s3e_carved_seal_step } from "typo/s3e-carved-seal";
function init() {
  s3e_carved_seal_add(#glyph0);
  s3e_carved_seal_add(#glyph1);
  s3e_carved_seal_add(#glyph2);
  s3e_carved_seal_add(#glyph3);
  s3e_carved_seal_add(#glyph5);
  s3e_carved_seal_add(#glyph6);
  s3e_carved_seal_add(#glyph7);
  s3e_carved_seal_setup(#c5796a, #ffe1a2, 3890ms);
}
function update(dt: time) { s3e_carved_seal_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s3e-carved-seal.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s3e-carved-seal.

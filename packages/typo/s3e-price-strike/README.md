# Dấu giá thay ca

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** món giá đặc biệt và quầy sáng. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Các ký tự giá rơi vào hàng đúng vị trí theo các nấc khác nhau. Có thể thay giá, nhưng giữ mỗi dấu phân cách trong ô riêng.

## Tích hợp

~~~dom
<script>
import { s3e_price_strike_add, s3e_price_strike_setup, s3e_price_strike_step } from "typo/s3e-price-strike";
function init() {
  s3e_price_strike_add(#glyph0);
  s3e_price_strike_add(#glyph1);
  s3e_price_strike_add(#glyph2);
  s3e_price_strike_add(#glyph3);
  s3e_price_strike_add(#glyph4);
  s3e_price_strike_add(#glyph5);
  s3e_price_strike_add(#glyph6);
  s3e_price_strike_setup(#e7b884, #fff3c7, 3160ms);
}
function update(dt: time) { s3e_price_strike_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s3e-price-strike.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s3e-price-strike.

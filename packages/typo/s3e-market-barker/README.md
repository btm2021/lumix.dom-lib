# Chữ gọi quầy

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển quầy thức ăn và lời mời. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Chuyển động và hiển thị

Các ký tự chẵn và lẻ nâng theo hai nhịp khác nhau, hợp câu mời ngắn có nhiều vị trí đặt biển.

## Tích hợp

~~~dom
<script>
import { s3e_market_barker_add, s3e_market_barker_setup, s3e_market_barker_step } from "typo/s3e-market-barker";
function init() {
  s3e_market_barker_add(#glyph0);
  s3e_market_barker_add(#glyph1);
  s3e_market_barker_add(#glyph2);
  s3e_market_barker_add(#glyph4);
  s3e_market_barker_add(#glyph5);
  s3e_market_barker_add(#glyph6);
  s3e_market_barker_setup(#9ed0c8, #f9bd72, 3290ms);
}
function update(dt: time) { s3e_market_barker_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s3e-market-barker.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s3e-market-barker.

# Chữ nối điểm ra

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển dẫn tới cửa ra. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Một dải nhấn sáng chạy từ đầu này qua đầu kia. Nền tĩnh giữ vùng đọc giữa các nhịp.

## Tích hợp

~~~dom
<script>
import { s4e_market_exit_chain_add, s4e_market_exit_chain_setup, s4e_market_exit_chain_step } from "typo/s4e-market-exit-chain";
function init() {
  s4e_market_exit_chain_add(#glyph0);
  s4e_market_exit_chain_add(#glyph1);
  s4e_market_exit_chain_add(#glyph2);
  s4e_market_exit_chain_add(#glyph4);
  s4e_market_exit_chain_add(#glyph5);
  s4e_market_exit_chain_setup(#ababc6, #e8cd9a, 4000ms);
}
function update(dt: time) { s4e_market_exit_chain_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-market-exit-chain.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-market-exit-chain.

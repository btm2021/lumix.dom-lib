# Chữ điểm số quầy

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển lấy số quầy. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Mỗi hai ký tự chuyển cùng một nhịp, còn chữ số cuối được nâng riêng. Đổi số trong phần tử chữ của cảnh khi cần.

## Tích hợp

~~~dom
<script>
import { s4e_kiosk_tally_add, s4e_kiosk_tally_setup, s4e_kiosk_tally_step } from "typo/s4e-kiosk-tally";
function init() {
  s4e_kiosk_tally_add(#glyph0);
  s4e_kiosk_tally_add(#glyph1);
  s4e_kiosk_tally_add(#glyph2);
  s4e_kiosk_tally_add(#glyph3);
  s4e_kiosk_tally_add(#glyph5);
  s4e_kiosk_tally_setup(#bc9eba, #e8be9a, 3600ms);
}
function update(dt: time) { s4e_kiosk_tally_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-kiosk-tally.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-kiosk-tally.

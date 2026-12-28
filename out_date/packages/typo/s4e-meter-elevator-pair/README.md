# Chữ điểm tầng kép

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển thang hàng và tầng. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Chữ số ở cuối đi lên rõ hơn phần tên tầng, dễ nhìn qua sảnh. Bản ghi không tự đồng bộ dữ liệu thang máy.

## Tích hợp

~~~dom
<script>
import { s4e_meter_elevator_pair_add, s4e_meter_elevator_pair_setup, s4e_meter_elevator_pair_step } from "typo/s4e-meter-elevator-pair";
function init() {
  s4e_meter_elevator_pair_add(#glyph0);
  s4e_meter_elevator_pair_add(#glyph1);
  s4e_meter_elevator_pair_add(#glyph2);
  s4e_meter_elevator_pair_add(#glyph3);
  s4e_meter_elevator_pair_add(#glyph5);
  s4e_meter_elevator_pair_setup(#a7afcd, #e7c5a8, 4660ms);
}
function update(dt: time) { s4e_meter_elevator_pair_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-meter-elevator-pair.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-meter-elevator-pair.

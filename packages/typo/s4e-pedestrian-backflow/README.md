# Chữ đi ngược nhịp

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển hướng người đi bộ. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Một nửa tiến trái và nửa còn lại theo hướng ngược. Khoảng chữ thay đổi nhẹ nhưng không đảo trật tự.

## Tích hợp

~~~dom
<script>
import { s4e_pedestrian_backflow_add, s4e_pedestrian_backflow_setup, s4e_pedestrian_backflow_step } from "typo/s4e-pedestrian-backflow";
function init() {
  s4e_pedestrian_backflow_add(#glyph0);
  s4e_pedestrian_backflow_add(#glyph1);
  s4e_pedestrian_backflow_add(#glyph3);
  s4e_pedestrian_backflow_add(#glyph4);
  s4e_pedestrian_backflow_add(#glyph5);
  s4e_pedestrian_backflow_add(#glyph6);
  s4e_pedestrian_backflow_setup(#9cb8c6, #f0d390, 4940ms);
}
function update(dt: time) { s4e_pedestrian_backflow_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-pedestrian-backflow.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-pedestrian-backflow.

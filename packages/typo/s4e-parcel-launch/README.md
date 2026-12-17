# Chữ chuyển điểm nhận

Tách tiêu đề thành các phần tử chữ, rồi đăng ký thứ tự từ trái sang phải. Hiệu ứng giữ nguyên nội dung và font; chỉ thay đổi vị trí, độ đậm hoặc màu theo nhịp. Hỗ trợ tối đa 16 phần tử.

**Dùng cho:** biển tủ gửi đồ. Hình preview.png kết xuất bằng bộ công cụ Lumix từ cảnh 192 × 64, phóng 4 lần để nhìn từng điểm LED.

## Cách hiển thị

Ký tự lên trước như được nhấc khỏi hàng băng, rồi trở về đúng vị trí. Dành cho lời nhắc lấy gói ngắn.

## Tích hợp

~~~dom
<script>
import { s4e_parcel_launch_add, s4e_parcel_launch_setup, s4e_parcel_launch_step } from "typo/s4e-parcel-launch";
function init() {
  s4e_parcel_launch_add(#glyph0);
  s4e_parcel_launch_add(#glyph1);
  s4e_parcel_launch_add(#glyph2);
  s4e_parcel_launch_add(#glyph4);
  s4e_parcel_launch_add(#glyph5);
  s4e_parcel_launch_setup(#c4abaa, #ffe0a7, 3500ms);
}
function update(dt: time) { s4e_parcel_launch_step(dt); }
</script>
~~~

Chạy [cảnh thử](../../TESTS/scenes/typo-s4e-parcel-launch.dom) để xem bản gốc và điều chỉnh. Lệnh kiểm tra: node devkit/lumix.mjs check typo/s4e-parcel-launch.

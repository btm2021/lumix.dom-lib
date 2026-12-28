# lumix/device 0.1.0

Lib hệ thống: board dưới cảnh, qua `sys/` (ADR-0156). Ba phần: **thông tin** (nhiệt, uptime, RSSI, fps, RAM, bản fw, cỡ tấm,
bit màu...), **điều khiển** (trần độ sáng, tắt/bật màn, next/prev/hold, emit, lịch độ sáng theo giờ), **thời gian** (giờ, ngày,
thứ, âm lịch, card đã có giờ chưa). Chỉ số: hàm `.dpv` không nhận/trả chuỗi, nên chữ (tên card, chuỗi fw, IP, SSID) do cảnh tự
gọi `text(d, name)` của `sys/board` (xem ví dụ). Không `el`, không native riêng; dịch ra `.dpv` được.

## API

| Hàm | Trả | Ghi chú |
|---|---|---|
| `DEV_NA` | hằng | "không có số" của `board.get` (-2147483648) |
| `dev_ok(v)` | bool | `v != DEV_NA` |
| `dev_temp()` `dev_uptime()` `dev_rssi()` `dev_fps()` `dev_ram()` `dev_psram()` `dev_level()` | int | °C, giây, dBm (`DEV_NA` khi không STA), khung/giây trước, byte SRAM nội / PSRAM trống, % độ sáng đang áp |
| `dev_fw()` `dev_fw_at_least(a, b, c)` | int, bool | `a·10000 + b·100 + c` (1.7.4 = 10704) |
| `dev_panel_w()` `dev_panel_h()` `dev_bits()` `dev_hz()` | int | cỡ tấm, bit màu, Hz quét |
| `dev_slot()` `dev_net()` `dev_vin()` `dev_scene_ms()` | int | slot OTA, mạng (0/1 AP/2 uplink), mV vào, ms cảnh đã chạy |
| `dev_rssi_bars()` | 0..4 | |
| `dev_light(pct)` | bool | trần độ sáng của cảnh 1..100 (chỉ **hạ** dưới mức người dùng; 100 = bỏ trần) |
| `dev_screen(on)` `dev_hold(on)` `dev_next()` `dev_prev()` | bool | tắt/bật màn (cảnh vẫn chạy), giữ mục danh sách phát (tự nhả 600 s), mục kế/trước |
| `dev_emit(code, v)` | | báo ra ngoài tên `"dev<code>"`; cảnh cần tên riêng thì gọi `emit("tên", v)` của `sys/control` |
| `dev_hm(h, m)` | int | giây trong ngày |
| `dev_sched_at(at, pct)` `dev_sched_clear()` | bool | mốc lịch (≤ 8): từ giây `at` mức `pct` (0 = tắt màn, 1..100 = trần sáng); mốc cuối ngày giữ tới mốc đầu |
| `dev_sched_step()` `dev_sched_level()` | int | gọi trong `update`: áp mốc đang hiệu lực (kiểm 1 lần/giây); trả mức đang áp, -1 chưa có |
| `dev_has_time()` `dev_synced()` | bool, int | có giờ chưa; 0 chưa, 1 RTC/chưa đồng bộ, 2 đã đồng bộ |
| `dev_clock()` `dev_hour()` `dev_minute()` `dev_second()` | int | giây từ 0:00, phần giờ; -1 khi chưa có giờ |
| `dev_date()` `dev_year()` `dev_month()` `dev_day()` | int | `yyyymmdd`; 0 khi chưa có giờ |
| `dev_weekday()` | int | 0 = thứ hai .. 6 = chủ nhật; -1 chưa có giờ |
| `dev_lunar()` `dev_lunar_day()` `dev_lunar_month()` `dev_lunar_leap()` | int, bool | âm lịch `mmdd` (+10000 tháng nhuận), 0 chưa có giờ / ngoài 2024-2050 |
| `dev_epoch()` `dev_tz()` `dev_until(at)` | int | giây Unix UTC; lệch múi phút; số giây tới giây-trong-ngày `at` (qua ngày nếu đã qua) |

Điều khiển: card giới hạn `brightness/screen/next/prev/hold` (xô 4, nạp 2/giây, mỗi cảnh) và bỏ lời gọi vượt. Lib giữ một bản
sao chậm hơn chút của xô đó và bỏ qua lời gọi không đổi giá trị: gọi mỗi khung cũng không tốn, không mất lệnh; hàm trả `false`
khi chưa gửi (gọi lại sau). Card gỡ trần sáng, tắt màn, hold khi cảnh dừng; không gì ghi NVS. `next/prev/hold` trả `E_NA` trên
firmware chưa có (kết quả kiểu V, script không đọc được).

## Ví dụ

```
import { dev_sched_at, dev_sched_step, dev_hm, dev_has_time, dev_hour, dev_minute, dev_weekday,
         dev_lunar_day, dev_lunar_month, dev_temp, dev_ok } from "lumix/device";
import { text } from "sys/board";
data ten: str(32) = "";
function init() {
  text(ten, name);                     // tên card vào data ten (kết quả muộn, khung sau)
  dev_sched_at(dev_hm(6, 0), 100);     // từ 6:00: không trần
  dev_sched_at(dev_hm(18, 0), 60);     // từ 18:00: trần 60 %
  dev_sched_at(dev_hm(23, 0), 0);      // từ 23:00: tắt màn (cảnh vẫn chạy); trước 6:00 giữ mốc cuối ngày
}
function update(dt: time) {
  dev_sched_step();
  if (dev_has_time()) {
    gio.text = pad(dev_hour(), 2) + ":" + pad(dev_minute(), 2);
    thu.text = sub("T2T3T4T5T6T7CN", 2 * dev_weekday(), 2) + " AL " + str(dev_lunar_day()) + "/" + str(dev_lunar_month());
  } else {
    gio.text = "--:--";
  }
  let t = dev_temp();
  nhiet.text = dev_ok(t) ? str(t) + "C" : "";
}
```

## Chi phí (192x64, runtime host `rt_script`, một nút cây một bước)

| Gì | Bước |
|---|---|
| một lần đọc `dev_temp()` (và mọi hàm đọc board) | 4 |
| `dev_hour()` / `dev_minute()` / `dev_second()` | 11 |
| `dev_light(p)` giá trị không đổi | 15 |
| `dev_sched_step()` 3 mốc | 16 tb / 177 tối đa (giây đổi mốc: bật màn + trần sáng) |
| cảnh thử `device-info.dom` (ghi 3 chữ mỗi khung) | 121 tb / 292 tối đa |

Đo bằng `packages/TESTS/run.py` (1000 khung), cảnh đo riêng trừ nền. Card (`.dpv`) đếm theo bước nhảy lùi, lời gọi, syscall
nên rẻ hơn; chưa đo trên card. `.dpv` của `device-info.dom`: 2 976 B. Chỉ hàm được dùng vào `.pdom`.

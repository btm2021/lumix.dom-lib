# lumix/board

Card tự nói về mình (`sys/board`) và lệnh màn hình (`sys/control`). Không giữ trạng thái. Số card không có: `b_ok(v)` false, chữ `--`.

Trường: `{firmware} {nhiet_do} {do_sang} {song} {chay_duoc} {man_hinh}`, và tới muộn (engine tự khai `data`, tự hỏi lại mỗi 30 giây): `{ten_card} {ip} {wifi}`.

- Số: `b_brightness b_temp b_uptime b_rssi b_fps b_ram b_width b_height b_bits b_hz b_net b_fw`. Hàm không trả được chữ (ngôn ngữ cấm); biểu thức ra chữ nằm trong `lumix.json`.
- Viết tay ngoài engine, lấy tên card, IP, 4 ký tự cuối MAC, tên Wi-Fi: script phải khai `data` rồi gọi `b_ask_name b_ask_ip b_ask_mac4 b_ask_wifi`:

```
data ten: str(48) = "--";
function xin() { b_ask_name(ten); }     // every(5s, xin); chữ: {{ ten }}
```

- Lệnh: `b_brightness_cap(pct)` (chỉ hạ), `b_screen(on)`, `b_next()`, `b_hold(on)`. Tới flux 1.8.3 `next` và `hold` vẫn trả -1 (firmware chưa làm).
- Máy giả lập chỉ có cỡ màn; mọi số khác là `--`.

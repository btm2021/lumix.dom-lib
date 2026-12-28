# lumix/game 1.0.0

Khung game nhỏ chạy ngay trên card: tới 24 vật chữ nhật có vận tốc (px/s), trọng lực, va chạm hộp, biên sân; một lưới tối đa 256 ô; phím; điểm, mạng, trạng thái chờ / chơi / hết. **Lib không vẽ**, chỉ cho toạ độ.

## Dùng
```
function init()  { g_reset(192, 64, 7); ball = g_spawn(95, 30, 2, 2); g_vel(ball, 40, 50); }
function update(dt: time) {
  let n = g_ticks(dt);                       // số bước 16 ms đến hạn (tối đa 4)
  while (n > 0) { g_tick(); g_bounce(ball, bar); n--; }   // va chạm đặt trong vòng này
}
key(left, g_key); key(right, g_key);         // import { key } from "sys/input", cảnh kind: game
```
- Va chạm xử lý sau mỗi `g_tick()` thì kết quả không phụ thuộc tốc độ hình. Khung trễ quá 64 ms thì phần dư bị bỏ.
- Trong một bước, vật không được đi quá (cỡ nó + cỡ vật cản), nếu không sẽ xuyên qua.
- Biên: `G_BOUNCE G_STOP G_WRAP G_GONE G_FREE` (`g_mode`); `g_edges(i)` trả bit `G_LEFT G_RIGHT G_TOP G_BOTTOM` của bước vừa rồi.
- `g_bounce(a, b)`: a bật ra khỏi b (b đứng yên). `g_grid_hit(i)`: bật khỏi ô chồng nhiều nhất, trả chỉ số ô (hàng * cột + cột), không xoá ô.

## Giới hạn
- **Card không có cảm ứng** và chỉ báo lúc nhấn phím, không báo nhả: `g_held` là "nhấn trong 200 ms gần đây" (`g_hold_ms`), `g_pressed` đúng trong một bước.
- **Card không lưu gì qua lần khởi động**: điểm mất khi tắt hoặc đổi cảnh.
- Mỗi script là một bản riêng: trạng thái không chia sẻ. Trường `{diem}`, `{mang}` chỉ có số trong script đã gọi `g_reset`, nơi khác hiện `--`.

Cảnh thử `test.dom`: phá gạch, phím trái / phải / ok, tự chơi khi 5 giây không bấm.

# typo/lyric-ball 0.1.0

Quả bóng nối các âm tiết bằng từng đường parabol. Chữ đổi màu đúng lúc bóng chạm, và bóng tắt trên đường về đầu câu.

## API

- `lyricball_add(e: el)`
- `lyricball_setup(baseIn: color, accentIn: color, periodIn: time, distanceIn: int)`
- `lyricball_step(dt: time)`

Trong `init()`, gọi `lyricball_add` theo thứ tự đọc rồi `lyricball_setup`. Trong `update(dt)`, gọi `lyricball_step(dt)` một lần mỗi khung. Dùng 2–23 từ trong các ô rộng bằng nhau cùng cao độ. Đăng ký chấm sau cùng, nằm chính giữa phía trên từ đầu. Chừa `distance` ở phía trên. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `x`, `y`, `alpha`, `color`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `base` | `#addaff` | #RRGGBB | Màu chữ |
| `accent` | `#ffcc55` | #RRGGBB | Màu nhấn |
| `period` | `4500` | 3000–16000 | Chu kỳ (ms) |
| `distance` | `14` | 4–22 | Biên độ (px) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #11142c"></div>
<div id="rl" rect="7,52,27,1" style="background: #9db2f5"></div>
<div id="rr" rect="158,52,27,1" style="background: #9db2f5"></div>
<div rect="0,45,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #9db2f5">Nhịp đọc cho bé</text></div>
<div rect="2,27,46,13"><text id="s0" style="font-family: pixel8; text-align: center; color: #9bcaff">LÊN</text></div>
<div rect="49,27,46,13"><text id="s1" style="font-family: pixel8; text-align: center; color: #9bcaff">RỪNG</text></div>
<div rect="96,27,46,13"><text id="s2" style="font-family: pixel8; text-align: center; color: #9bcaff">XUỐNG</text></div>
<div rect="143,27,46,13"><text id="s3" style="font-family: pixel8; text-align: center; color: #9bcaff">BIỂN</text></div>
<div id="dot" rect="23,26,4,4" style="background: #ffe461"></div>
</scene>
<script seed="37">
import { lyricball_add, lyricball_setup, lyricball_step } from "typo/lyric-ball";
function init() {
  lyricball_add(#s0);
  lyricball_add(#s1);
  lyricball_add(#s2);
  lyricball_add(#s3);
  lyricball_add(#dot);
  lyricball_setup(#addaff, #ffcc55, 4500ms, 14);
}
function update(dt: time) {
  lyricball_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-lyric-ball.dom](../../TESTS/scenes/typo-lyric-ball.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/lyric-ball`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.

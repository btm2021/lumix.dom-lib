# typo/flap-board 0.1.0

Cặp mặt chữ trên từng ô thay nhau rời khe và trở lại như bảng lật cơ học. Hai dòng có cùng số ô, đổi dần từ trái sang phải.

## API

- `flapboard_add(e: el)`
- `flapboard_setup(periodIn: time)`
- `flapboard_step(dt: time)`

Trong `init()`, gọi `flapboard_add` theo thứ tự đọc rồi `flapboard_setup`. Trong `update(dt)`, gọi `flapboard_step(dt)` một lần mỗi khung. Mỗi ô có hai chữ đặt trùng nhau. Gọi `flapboard_add` thành cặp theo thứ tự A, B. Chỉ dùng cho nội dung trang trí vì giữa nhịp có thể xuất hiện từ ghép tạm. Mỗi nhóm nhận tối đa 24 phần tử; điều khiển `y`, `alpha`.

| Đối số | Mặc định | Phạm vi | Ý nghĩa |
|---|---|---|---|
| `period` | `8100` | 5200–16000 | Chu kỳ (ms) |

## Ví dụ · 192 × 64

```html
<scene size="192x64">
<div id="basebg" rect="0,0,192,64" style="background: #100d19"></div>
<div id="rl" rect="7,53,31,1" style="background: #e3af89"></div>
<div id="rr" rect="154,53,31,1" style="background: #e3af89"></div>
<div rect="0,46,192,13"><text id="note" style="font-family: pixel8; text-align: center; color: #e3af89">Lịch khởi hành</text></div>
<div id="ch0" rect="42,9,16,34" style="background: #282539"></div>
<div id="hr0" rect="42,26,16,1" style="background: #0f0d1f"></div>
<div rect="42,12,16,26"><text id="g00" style="font-family: pixel16; text-align: center; color: #ffe796">H</text></div>
<div rect="42,12,16,26"><text id="g01" style="font-family: pixel16; text-align: center; color: #83eadb">Đ</text></div>
<div id="ch1" rect="60,9,16,34" style="background: #282539"></div>
<div id="hr1" rect="60,26,16,1" style="background: #0f0d1f"></div>
<div rect="60,12,16,26"><text id="g10" style="font-family: pixel16; text-align: center; color: #ffe796">À</text></div>
<div rect="60,12,16,26"><text id="g11" style="font-family: pixel16; text-align: center; color: #83eadb">À</text></div>
<div id="ch2" rect="78,9,16,34" style="background: #282539"></div>
<div id="hr2" rect="78,26,16,1" style="background: #0f0d1f"></div>
<div rect="78,12,16,26"><text id="g20" style="font-family: pixel16; text-align: center; color: #ffe796"> </text></div>
<div rect="78,12,16,26"><text id="g21" style="font-family: pixel16; text-align: center; color: #83eadb"> </text></div>
<div id="ch3" rect="96,9,16,34" style="background: #282539"></div>
<div id="hr3" rect="96,26,16,1" style="background: #0f0d1f"></div>
<div rect="96,12,16,26"><text id="g30" style="font-family: pixel16; text-align: center; color: #ffe796">N</text></div>
<div rect="96,12,16,26"><text id="g31" style="font-family: pixel16; text-align: center; color: #83eadb">L</text></div>
<div id="ch4" rect="114,9,16,34" style="background: #282539"></div>
<div id="hr4" rect="114,26,16,1" style="background: #0f0d1f"></div>
<div rect="114,12,16,26"><text id="g40" style="font-family: pixel16; text-align: center; color: #ffe796">Ộ</text></div>
<div rect="114,12,16,26"><text id="g41" style="font-family: pixel16; text-align: center; color: #83eadb">Ạ</text></div>
<div id="ch5" rect="132,9,16,34" style="background: #282539"></div>
<div id="hr5" rect="132,26,16,1" style="background: #0f0d1f"></div>
<div rect="132,12,16,26"><text id="g50" style="font-family: pixel16; text-align: center; color: #ffe796">I</text></div>
<div rect="132,12,16,26"><text id="g51" style="font-family: pixel16; text-align: center; color: #83eadb">T</text></div>
</scene>
<script seed="37">
import { flapboard_add, flapboard_setup, flapboard_step } from "typo/flap-board";
function init() {
  flapboard_add(#g00);
  flapboard_add(#g01);
  flapboard_add(#g10);
  flapboard_add(#g11);
  flapboard_add(#g20);
  flapboard_add(#g21);
  flapboard_add(#g30);
  flapboard_add(#g31);
  flapboard_add(#g40);
  flapboard_add(#g41);
  flapboard_add(#g50);
  flapboard_add(#g51);
  flapboard_setup(8100ms);
}
function update(dt: time) {
  flapboard_step(dt);
}
</script>
```

## Card

Không cần canvas hoặc phông ngoài. Mỗi bước giới hạn `dt` trong 0–100 ms. Tránh gắn track CSS lên cùng thuộc tính mà gói điều khiển.

Cảnh kiểm thử: [typo-flap-board.dom](../../TESTS/scenes/typo-flap-board.dom). Kiểm tra tại thư mục gốc: `node devkit/lumix.mjs check typo/flap-board`. Số bước VM tối đa do reviewer đo bằng `dpv_play` native.

# fx/lane-signal-flip 0.1.1

Hàng 1 đến 4 ô đèn làn, như cổng đèn báo làn ở trạm thu phí. Mỗi ô khởi đầu là dấu X cấm; lần lượt từ trái sang phải, cách nhau 450 ms, ô co bề ngang về 0 trong 160 ms (ease-in), đổi thành mũi tên chỉ hướng, mở ra 108% trong 220 ms (ease-out) rồi lùi về 100% trong 80 ms. Sau ô cuối, cả hàng sáng lên một nhịp 300 ms rồi giữ viền sáng nhẹ tới hết chu kỳ. Canvas đục: đặt dưới nội dung, trong một `<div rect>` đúng vùng cần vẽ (ô vuông tự chọn theo `cv.w`, `cv.h`).

## API
- `enum Dir` (down, right, up, left), `enum Tint` (classic, amber, violet)
- `setup(w: int, h: int, count: int, dirv: int, tintv: int, start: int, pause: int, period: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 1..4 (3) Số ô đèn; `dir` down|right|up|left (down) Hướng mũi tên; `tint` classic|amber|violet (classic) Bộ màu; `start` 0..20000 ms (600) Lúc ô đầu lật; `pause` 0..10000 ms (0) Chờ thêm sau ô đầu; `period` 2000..60000 ms (6000) Chu kỳ.

## Ví dụ
```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "fx/lane-signal-flip";
function init() { setup(cv.w, cv.h, 3, 0, 0, 600, 0, 6000); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Bản 0.1.1: cho phép 1 ô (ô lớn một mình), nền ô tô màu theo trạng thái, dấu X thở sáng tối từng 120 ms trong lúc chờ tới lượt lật.

## Card
Màu chỉ là hằng (chọn bằng enum), chỉ vẽ dải ô đèn. Đo trên cảnh thử (192x64, 3 ô): tối đa khoảng 2100 bước VM mỗi khung lúc đang lật (đắt; chỉ dùng một canvas loại này mỗi lúc, nên vùng canvas nhỏ hơn cả tấm). Cảnh thử: packages/TESTS/scenes/fx-lane-signal-flip.dom.

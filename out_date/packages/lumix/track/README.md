# lumix/track 0.1.0

Sự kiện chuẩn chứng minh phát và tương tác cho quảng cáo (`track.play`, `track.view`, `track.scan`, `track.touch`), gửi bằng `emit()` ở nhịp card nhận (card giữ 8, nạp lại 4/giây: ADR-0156 mục 6). Đếm theo loại và mã nội dung (0..7), gửi lần lượt, mỗi khoảng tối đa một lần, gộp: `v = id * 65536 + count` (số đếm từ lần gửi trước của cặp đó, ≤ 65535); `view` gửi `id * 65536 + giây`. Card giữ 8 emit gần nhất ở `GET /api/v1/rt2` (`sys.emit`) và devlog; báo cáo cloud đọc ở đó.

Chỉ số nguyên / số cố định, không native riêng, tất định (cùng input, cùng seed: cùng khung). Dịch được cả `.pdom` (runtime cây) lẫn `.dpv` (VM của card, `dpvm.py compile`). Native `sys/` gói gọi: 67.

## Ví dụ

```html
<scene size="192x64">
<div id="nen" rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { trk_interval, trk_play, trk_tick } from "lumix/track";
let t = 0;
function init() { trk_interval(2000); }
function update(dt: time) {
  t += int(dt);
  if (t >= 10000) { t -= 10000; trk_play(3); }   // the ad (content 3) ran once more
  trk_tick(dt);                                   // one emit("track.play", 3 * 65536 + n) at most every 2 s
}
function draw() { clear(#000000); }
</script>
```

(Ví dụ trên đã dịch thử qua `prepare.py --pdom 3` và `dpvm.py compile`.) Cảnh test đầy đủ: `packages/TESTS/scenes/track-ads.dom`.

## API

| Hàm / hằng | Mô tả |
|---|---|
| `enum Ev { play, view, scan, touch }` | Kinds of event. |
| `trk_interval(ms: int)` | Interval between emits in ms (default 300 = 3.3 a second; the card refills 4 a second). |
| `trk_play(id: int)` | Content id (0..7) was played (call at its start: proof of play). |
| `trk_scan(id: int)` | QR of content id was scanned (from the cloud's command, or a sys/qr event when it exists). |
| `trk_touch(id: int)` | Content id was touched / a key chose it. |
| `trk_view_begin(id: int)` | A view of content id begins (ends the running one). The view is sent in whole seconds when it ends. |
| `trk_view_end()` | The running view ends: its seconds are queued (a view under 1 s is not sent). |
| `trk_tick(dt: time)` | Counts the view and sends at most one pending event. Call from update(dt) (~15 steps, up to ~150 when sending). |
| `trk_count(k: int): int` | Events of kind k (int of Ev) since the scene started (views: views ended). |
| `trk_sent(): int` | Emits made. |
| `trk_pending(): int` | Pairs waiting to be sent. |
| `trk_view_ms(): int` | ms of the running view (0 when none). |

## Chi phí (192x64)

Đo bằng `packages/TESTS/run.py` 2026-12-17, runtime cây của host (1 bước = 1 nút cây), 1000 khung 16 ms, trung bình/đỉnh không tính khung 0, gồm cả `clear()` của cảnh (~770 bước) và phần test của cảnh. Trên card `.dpv` đếm rẻ hơn (nhảy lùi, lời gọi, syscall, pixel). `.dpv` = kích thước chương trình VM của cảnh test.

| Cảnh | Đường | Bước/khung TB | Đỉnh | .pdom B | .dpv B |
|---|---|---|---|---|---|
| `track-ads.dom` | pdom | 74 | 498 | 8330 | 2696 |

## Lưu ý

- `trk_tick(dt)` mỗi khung; khi không có gì chờ gửi nó gần như miễn phí (bộ đếm `np`).
- Chưa có đường nhận "đã quét" thật: QR động cần `sys/qr`, chạm cần `sys/input` `tap` (cần `el`, `.dpv` chưa dịch) hoặc `pad()` (chưa có). Hôm nay cảnh gọi `trk_scan(id)` từ `on("command:…")`.

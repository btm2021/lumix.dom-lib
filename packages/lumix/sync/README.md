# lumix/sync 0.1.0

Cùng pha hoạt ảnh trên mọi card ở cùng thời điểm, tính từ giờ thật (`sys/clock`): hai mặt một bảng, một dãy card, một bức tường. Pha = (ms từ 1970-01-01 giờ địa phương + lệch) mod chu kỳ, tính không cần số 64 bit; phần nghìn giây trong giây lấy từ mép `clock()` + `dt`, nên các card khớp nhau trong 1-2 khung khi giờ của chúng khớp (SNTP / đồng bộ edge). Không có giờ thì chạy theo đồng hồ riêng của cảnh (`sy_ok()` false). Dùng pha để lái tween, chỉ số slide, vòng màu.

Chỉ số nguyên / số cố định, không native riêng, tất định (cùng input, cùng seed: cùng khung). Dịch được cả `.pdom` (runtime cây) lẫn `.dpv` (VM của card, `dpvm.py compile`). Native `sys/` gói gọi: 64, 65.

## Ví dụ

```html
<scene size="192x64">
<div id="nen" rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { sy_tick, sy_index, sy_t } from "lumix/sync";
function update(dt: time) { sy_tick(dt); }
function draw() {
  clear(#000000);
  let x = sy_t(4000) * 184 / 65536;              // a dot crossing the panel every 4 s, same place on every card
  fill(x, 28, 8, 8, sy_index(1000, 2) == 0 ? #ff0000 : #0000ff);
}
</script>
```

(Ví dụ trên đã dịch thử qua `prepare.py --pdom 3` và `dpvm.py compile`.) Cảnh test đầy đủ: `packages/TESTS/scenes/sync-phase.dom`.

## API

| Hàm / hằng | Mô tả |
|---|---|
| `sy_phase_of(days: int, ms: int, period: int): int` | Phase in 0..period-1 of day number days (since 1970-01-01) at ms since 00:00: the same on every card. |
| `sy_tick(dt: time)` | Reads the clock. Call once per frame from update(dt). |
| `sy_ok(): bool` | The card has the time (phases agree between cards). |
| `sy_locked(): bool` | The ms inside the second are known (a change of clock() was seen): phases agree to a frame or two. |
| `sy_offset(ms: int)` | ms added to this card's time: a second face that should lag, or a wave along a row of cards (id * 200). |
| `sy_ms(): int` | ms since 00:00 local (with the offset); the scene's own clock without the time. |
| `sy_phase(period: int): int` | Phase 0..period-1 (ms) of now: the same on every card. |
| `sy_index(period: int, n: int): int` | Which of n items (each shown period ms) is up now: slides in step across cards. |
| `sy_t(period: int): int` | Phase of now as 0..65535 (Q16) of period: a tween position. |

## Chi phí (192x64)

Đo bằng `packages/TESTS/run.py` 2026-12-17, runtime cây của host (1 bước = 1 nút cây), 1000 khung 16 ms, trung bình/đỉnh không tính khung 0, gồm cả `clear()` của cảnh (~770 bước) và phần test của cảnh. Trên card `.dpv` đếm rẻ hơn (nhảy lùi, lời gọi, syscall, pixel). `.dpv` = kích thước chương trình VM của cảnh test.

| Cảnh | Đường | Bước/khung TB | Đỉnh | .pdom B | .dpv B |
|---|---|---|---|---|---|
| `sync-phase.dom` | lsb | 477 | 504 | 7549 | 5920 |

## Lưu ý

- `sy_t(period)` trả Q16 (0..65535) cho `lumix/ease`/`lumix/tween` (lib-found).
- `sy_locked()` đúng sau mép giây đầu tiên (pha ms chính xác); trước đó pha lệch tối đa 1 s.
- Độ khớp giữa các card bằng độ khớp đồng hồ của chúng; gói không đo được độ lệch giữa card.

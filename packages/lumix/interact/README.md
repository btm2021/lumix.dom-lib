# lumix/interact 0.1.0

Tương tác khán giả trên bảng: bình chọn (tối đa 8 lựa chọn, số phiếu, phần trăm, người dẫn đầu, thanh lớn dần mượt) và quay số (cuộn số quay rồi dừng đúng người thắng với ease-out, rút không lặp từ seed). Input từ cảnh: `key(...)` của `sys/input` (`kind: interactive`), `on("command:…")` từ cloud, hoặc số phiếu đẩy về bằng dữ liệu (`iv_set`).

Chỉ số nguyên / số cố định, không native riêng, tất định (cùng input, cùng seed: cùng khung). Dịch được cả `.pdom` (runtime cây) lẫn `.dpv` (VM của card, `dpvm.py compile`).

## Ví dụ

```html
<!-- <description>: kind: interactive -->
<scene size="192x64">
<div id="nen" rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { key } from "sys/input";
import { iv_setup, iv_vote, iv_tick, iv_bars, sp_seed, sp_pick, sp_start, sp_tick, sp_reel } from "lumix/interact";
function init() { iv_setup(4); sp_seed(2026); }
key(k1, () => { iv_vote(0); });
key(k2, () => { iv_vote(1); });
key(k3, () => { iv_vote(2); });
key(k4, () => { iv_vote(3); });
key(ok, () => { sp_start(30, sp_pick(30), 3000, 2); });
function update(dt: time) { iv_tick(dt); sp_tick(dt); }
function draw() {
  clear(#000000);
  iv_bars(2, 4, 110, 11, 4, #3060c0, #ffcc00);
  sp_reel(140, 4, 48, 18, #ffffff, #803000);
}
</script>
```

(Ví dụ trên đã dịch thử qua `prepare.py --pdom 3` và `dpvm.py compile`.) Cảnh test đầy đủ: `packages/TESTS/scenes/interact-vote.dom`.

## API

| Hàm / hằng | Mô tả |
|---|---|
| `iv_setup(n: int)` | A vote with n options (1..8), all at 0. |
| `iv_vote(i: int)` | One vote for option i. |
| `iv_set(i: int, n: int)` | Sets the count of option i (a tally pushed from the cloud). |
| `iv_count(i: int): int` | Count of option i, all votes, number of options. |
| `iv_total(): int` | (như trên) |
| `iv_n(): int` | (như trên) |
| `iv_pct10(i: int): int` | Share of option i in tenths of a percent (0..1000). |
| `iv_lead(): int` | The option with most votes (-1 with no votes or a tie at the top). |
| `iv_tick(dt: time)` | Eases the shown counts towards the real ones (bars grow in ~0.3 s). Call from update(dt). |
| `iv_bar(i: int, w: int): int` | Shown (eased) length of option i's bar out of w px, scaled to the largest count. |
| `iv_bars(x: int, y: int, w: int, h: int, gap: int, c: color, lc: color)` | Horizontal bars, one row of h px per option from y (gap px between), w px long at most; leader in lc, others c. Call from draw(). |
| `sp_seed(s: int)` | Seed of the draw (the same seed gives the same winners). |
| `sp_pick(n: int): int` | A winner among n (1..32) entries not drawn before (-1 when all were): xorshift32 from sp_seed. Keep n the same between two sp_seed calls. |
| `sp_start(n: int, winner: int, ms: int, turns: int)` | Spins a reel of n entries to land on winner after ms, passing at least turns whole laps. |
| `sp_tick(dt: time)` | Advances the reel. Call from update(dt). |
| `sp_pos(): int` | Entry under the pointer now, and how far (0..255) the reel is towards the next one. |
| `sp_frac(): int` | (như trên) |
| `sp_spinning(): bool` | Spinning; stopped this tick (one frame: confetti); stopped. |
| `sp_just_done(): bool` | (như trên) |
| `sp_done(): bool` | (như trên) |
| `sp_reel(x: int, y: int, w: int, h: int, c: color, hi: color)` | Reel window at x, y, w wide, rows of h px: the entry before, the one under the pointer and the next, numbered from 1 (entry + 1), rolling smoothly; pointer row on a hi bar. Text in c. Call from draw() (3 text layers). |

## Chi phí (192x64)

Đo bằng `packages/TESTS/run.py` 2026-12-17, runtime cây của host (1 bước = 1 nút cây), 1000 khung 16 ms, trung bình/đỉnh không tính khung 0, gồm cả `clear()` của cảnh (~770 bước) và phần test của cảnh. Trên card `.dpv` đếm rẻ hơn (nhảy lùi, lời gọi, syscall, pixel). `.dpv` = kích thước chương trình VM của cảnh test.

| Cảnh | Đường | Bước/khung TB | Đỉnh | .pdom B | .dpv B |
|---|---|---|---|---|---|
| `interact-vote.dom` | pdom | 1826 | 2537 | 12386 | 2968 |

## Lưu ý

- Bình chọn từ điện thoại cần `sys/input` `pad()` (chưa có trong flux 1.7.4). Đề xuất: `pad(f)` nhận (người, nút) qua QR → trang web → cloud → card; trong lúc chờ, cloud cộng phiếu và đẩy tổng bằng `iv_set`.
- `sp_pick` dùng xorshift32 từ `sp_seed`: cùng seed cùng thứ tự người thắng (kiểm được sau sự kiện). Giữ nguyên `n` giữa hai lần `sp_seed`.
- `sp_reel` vẽ 3 lớp text số (1-based) và 1 fill.

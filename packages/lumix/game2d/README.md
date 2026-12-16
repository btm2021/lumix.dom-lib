# lumix/game2d 0.1.0

Bộ máy game nhỏ trên canvas: 24 hộp (sprite vẽ bằng hình chữ nhật) có vận tốc, trọng lực, tường; va chạm AABB giữa các hộp; tilemap (1 byte/ô, 0 = trống) mà hộp va vào; camera cuộn; điểm, kỷ lục, mạng, chế độ game có đồng hồ riêng. Vị trí số nguyên 1/256 px, vận tốc px/giây: cùng input thì cùng khung (tất định). Phím từ `sys/input` (`kind: game`): `key(left, …)` gọi `g2_vel()`; bảng không phím chạy AI demo (xem cảnh test).

Chỉ số nguyên / số cố định, không native riêng, tất định (cùng input, cùng seed: cùng khung). Dịch được cả `.pdom` (runtime cây) lẫn `.dpv` (VM của card, `dpvm.py compile`).

## Ví dụ

```html
<!-- <description>: kind: game -->
<scene size="192x64">
<div id="nen" rect="0,0,192,64"><canvas id="cv"></canvas></div>
</scene>
<script for="cv">
import { key } from "sys/input";
import { G_GRAV, G_TILES, g2_world, g2_spawn, g2_vel, g2_vx, g2_vy, g2_ground, g2_map, g2_tiles_rect, g2_step, g2_paint, g2_paint_tiles } from "lumix/game2d";
let me = -1;
function init() { g2_world(192, 64, 500); g2_map(24, 8, 8); g2_tiles_rect(0, 7, 23, 7, 1); me = g2_spawn(1, 10, 40, 5, 7, G_GRAV + G_TILES); }
key(left, () => { g2_vel(me, -60, g2_vy(me)); });
key(right, () => { g2_vel(me, 60, g2_vy(me)); });
key(ok, () => { if (g2_ground(me)) { g2_vel(me, g2_vx(me), -190); } });
function update(dt: time) { g2_step(dt); }
function draw() { clear(#000010); g2_paint_tiles(192, #2a8f2a, #8f5a2a, #808080); g2_paint(1, #ffffff); }
</script>
```

(Ví dụ trên đã dịch thử qua `prepare.py --pdom 3` và `dpvm.py compile`.) Cảnh test đầy đủ: `packages/TESTS/scenes/game2d-runner.dom`.

## API

| Hàm / hằng | Mô tả |
|---|---|
| `const G_GRAV` | Flags of a box: gravity pulls it, it stops at solid tiles, it bounces off the world's walls, it is removed when it leaves the world. Add them: G_GRAV + G_TILES. |
| `const G_TILES` | (như trên) |
| `const G_BOUNCE` | (như trên) |
| `const G_CULL` | (như trên) |
| `g2_world(w: int, h: int, gravity: int)` | World size in px (walls of G_BOUNCE, end of G_CULL) and gravity in px/s^2 (e.g. 400). Clears the boxes. |
| `g2_spawn(k: int, x: int, y: int, w: int, h: int, f: int): int` | New box of kind k (1..255) at x, y (px) of w x h with flags f; returns its id 0..23, -1 when all are in use. |
| `g2_kill(i: int)` | Removes box i. |
| `g2_alive(i: int): bool` | Box i is in use; its kind (0 free). |
| `g2_kind(i: int): int` | (như trên) |
| `g2_vel(i: int, vx: int, vy: int)` | Velocity of box i in px per second. |
| `g2_pos(i: int, x: int, y: int)` | Moves box i to x, y px. |
| `g2_x(i: int): int` | Position (px), velocity (px/s) of box i. |
| `g2_y(i: int): int` | (như trên) |
| `g2_vx(i: int): int` | (như trên) |
| `g2_vy(i: int): int` | (như trên) |
| `g2_ground(i: int): bool` | Box i stands on a solid tile or the world's floor (after the last g2_step). |
| `g2_map(cols: int, rows: int, tile: int)` | Tile map of cols x rows (cols * rows <= 2048, rows <= 32) of tile px each; all cells empty. |
| `g2_tile(c: int, r: int, v: int)` | Sets cell c, r to v (0 empty, 1..255 solid of kind v). |
| `g2_tiles_rect(c0: int, r0: int, c1: int, r1: int, v: int)` | Fills cells c0..c1, r0..r1 (inclusive) with v. |
| `g2_tile_at(x: int, y: int): int` | Tile value at world pixel x, y (0 outside the map). |
| `g2_step(dt: time)` | Moves every box by dt: gravity, tiles, walls, culling. Call from update(dt) (~60-200 steps a box on the host). |
| `g2_hit(a: int, b: int): bool` | Boxes a and b overlap. |
| `g2_first(i: int, k: int): int` | First box of kind k overlapping box i (-1 none): coins taken, enemies touched. |
| `g2_count(k: int): int` | Boxes of kind k alive. |
| `g2_cam(x: int)` | Camera left edge in world px (clamped to the world), and a follow that keeps box i between margin px of the edges of a view vw px wide. |
| `g2_follow(i: int, vw: int, margin: int)` | (như trên) |
| `g2_cam_x(): int` | (như trên) |
| `g2_score_add(n: int)` | Score, best (kept for the scene's life), lives, game mode (the scene's own numbers) and ms in the mode. |
| `g2_score_set(n: int)` | (như trên) |
| `g2_score(): int` | (như trên) |
| `g2_best(): int` | (như trên) |
| `g2_lives_set(n: int)` | (như trên) |
| `g2_lives_add(n: int)` | (như trên) |
| `g2_lives(): int` | (như trên) |
| `g2_mode_set(m: int)` | (như trên) |
| `g2_mode(): int` | (như trên) |
| `g2_mode_ms(): int` | (như trên) |
| `g2_paint(k: int, c: color)` | Draws every box of kind k as a filled rect in colour c, through the camera (call from draw()). |
| `g2_paint_tiles(vw: int, c1: color, c2: color, c3: color)` | Draws the tiles through the camera, view vw px wide: value 1 in c1, 2 in c2, 3 and up in c3 (runs of equal cells in a row are one fill; empty rows are skipped; ~10 steps a visible cell on the host). |

## Chi phí (192x64)

Đo bằng `packages/TESTS/run.py` 2026-12-17, runtime cây của host (1 bước = 1 nút cây), 1000 khung 16 ms, trung bình/đỉnh không tính khung 0, gồm cả `clear()` của cảnh (~770 bước) và phần test của cảnh. Trên card `.dpv` đếm rẻ hơn (nhảy lùi, lời gọi, syscall, pixel). `.dpv` = kích thước chương trình VM của cảnh test.

| Cảnh | Đường | Bước/khung TB | Đỉnh | .pdom B | .dpv B |
|---|---|---|---|---|---|
| `game2d-runner.dom` | pdom | 4294 | 4840 | 22157 | 6456 |

## Lưu ý

- Vẽ bằng `fill`: `g2_paint_tiles` gộp các ô liền nhau cùng giá trị thành một fill, bỏ hàng trống; `g2_paint(k, c)` mỗi loại một màu. Sprite ảnh (`sprite()`) chưa dùng: cần sheet ảnh từ trình dịch.
- Một bước `g2_step` ~60-200 bước host cho mỗi hộp (tile va chạm tốn nhất); vòng lặp dừng ở slot cao nhất đang dùng.
- Cảnh test runner (6 hộp, map 48x8) chạy ~4300 bước/khung trên host nên đặt `budget="6000"`. Trên card `.dpv` rẻ hơn nhiều (đếm nhảy lùi, lời gọi, syscall).
- `kind: game` + `key()` dịch được cả `.pdom` và `.dpv`; host fxplay của run.py không nạp được (REQ thiếu native 136), nên test tự động dùng AI.

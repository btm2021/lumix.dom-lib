# lumix/feeds 0.1.0

Các trường dữ liệu chuẩn cho bảng hiệu (giá vàng, tỷ giá, thời tiết, xổ số) và cách hiển thị: giá trị, giá trị trước, xu hướng (lên/xuống), tuổi và độ cũ, nháy sau khi đổi, icon thời tiết theo mã và mũi tên xu hướng trên canvas. Dữ liệu vào qua cảnh (module không có `data`/`on`): khai báo `data`, đăng ký (`sys/data`) hoặc lấy (`sys/net`), rồi truyền số: `on("data:gia", () => fd_set(int(Feed.gold_buy), gia))`.

Chỉ số nguyên / số cố định, không native riêng, tất định (cùng input, cùng seed: cùng khung). Dịch được cả `.pdom` (runtime cây) lẫn `.dpv` (VM của card, `dpvm.py compile`).

## Ví dụ

```html
<scene size="192x64">
<div id="nen" rect="0,0,24,24"><canvas id="cv"></canvas></div>
<div id="r1" rect="30,4,160,10"><text id="vang">00.000.000</text></div>
</scene>
<script for="cv">
import { Feed, fd_set, fd_tick, fd_get, fd_trend, fd_sky, fd_icon, fd_arrow } from "lumix/feeds";
data gia: int = 0;
data thoitiet: int = 0;
on("data:gia", () => { fd_set(int(Feed.gold_buy), gia); #vang.text = vnd(gia); });
on("data:thoitiet", () => { fd_set(int(Feed.wcode), thoitiet); });
function update(dt: time) { fd_tick(dt); }
function draw() {
  clear(#000000);
  fd_icon(0, 0, 16, 0, #ffcc00, #c0c0c0, #3080ff);
  fd_arrow(18, 4, fd_trend(int(Feed.gold_buy)), #00ff00, #ff3030, #808080);
}
</script>
```

(Ví dụ trên đã dịch thử qua `prepare.py --pdom 3` và `dpvm.py compile`.) Cảnh test đầy đủ: `packages/TESTS/scenes/feeds-board.dom`.

## API

| Hàm / hằng | Mô tả |
|---|---|
| `enum Feed { gold_buy, gold_sell, usd_buy, usd_sell, eur_buy, eur_sell, temp, humid, wcode, rain, lotto, custom1, custom2, custom3, custom4 }` | The standard fields. Units: gold in thousand VND per lượng (85500 = 85.500.000 đ), exchange rates in VND, temp in tenths of a degree C (285 = 28,5 °C), humid in %, wcode a WMO weather code (0..99), rain in tenths of a mm, lotto the special prize as a number; custom1..4 free. |
| `enum Sky { clear, partly, cloudy, fog, drizzle, rain, snow, storm }` | Sky of a WMO weather code (fd_sky). |
| `fd_set(f: int, x: int)` | Sets field f (Feed as int) to x: from on("data:...") or a fetch. The first value has trend 0. |
| `fd_reset()` | Marks every field as never set (call from init(): ages start at -1). |
| `fd_tick(dt: time)` | Ages every field by dt. Call from update(dt) (~100 steps). |
| `fd_get(f: int): int` | Value of field f (0 before the first). |
| `fd_prev(f: int): int` | The value before the last change. |
| `fd_trend(f: int): int` | Direction of the last change: 1 up, -1 down, 0 none yet. |
| `fd_delta(f: int): int` | Size of the last change (value - previous). |
| `fd_has(f: int): bool` | The field has a value. |
| `fd_age(f: int): int` | ms since the last value (-1 never). |
| `fd_stale(f: int, max_ms: int): bool` | No value, or older than max_ms: show "--" or grey it. |
| `fd_flash(f: int): bool` | Within 3 s of a change: blink with (fd_flash(f) && (ms / 250) % 2 == 0) or colour it. |
| `fd_flash_ms(f: int): int` | ms of the flash left (0..3000), for a fade. |
| `fd_pct10(f: int): int` | Change in tenths of a percent of the previous value (rounded toward 0): 85500 after 85000 -> 5 (0,5 %). |
| `fd_sky(c: int): Sky` | Sky of WMO weather code c: 0 clear, 1-2 partly, 3 cloudy, 45-48 fog, 51-57 drizzle, 61-67 / 80-82 rain, 71-77 / 85-86 snow, 95-99 storm. |
| `fd_icon(x: int, y: int, s: int, ph: int, sun: color, cloud: color, drop: color)` | Weather icon 16 x 12 at x, y for sky s (int of Sky); ph = animation phase (e.g. ms / 100) moves the drops and flakes. Colours: sun, cloud, drop (rain, snow, lightning). Fills only (~20-60 steps). |
| `fd_arrow(x: int, y: int, trend: int, up: color, down: color, flat: color)` | Trend arrow 5 x 5 at x, y: up in up colour, down in down colour, 0 (no change yet) a dash in flat. |

## Chi phí (192x64)

Đo bằng `packages/TESTS/run.py` 2026-12-17, runtime cây của host (1 bước = 1 nút cây), 1000 khung 16 ms, trung bình/đỉnh không tính khung 0, gồm cả `clear()` của cảnh (~770 bước) và phần test của cảnh. Trên card `.dpv` đếm rẻ hơn (nhảy lùi, lời gọi, syscall, pixel). `.dpv` = kích thước chương trình VM của cảnh test.

| Cảnh | Đường | Bước/khung TB | Đỉnh | .pdom B | .dpv B |
|---|---|---|---|---|---|
| `feeds-board.dom` | pdom | 1668 | 1938 | 16540 | 3676 |

## Lưu ý

- Trường (enum `Feed`): `gold_buy`, `gold_sell` (đồng/lượng), `usd_buy`, `usd_sell`, `eur_buy`, `eur_sell` (đồng), `temp` (0.1 °C), `humid` (%), `wcode` (mã WMO), `rain` (0.1 mm), `lotto` (số giải), `custom1..4`.
- Mã thời tiết WMO → `Sky` (clear, partly, cloudy, fog, drizzle, rain, snow, storm) bằng `fd_sky(code)`; `fd_icon` vẽ icon theo `Sky` với pha hoạt ảnh `ph`.
- Chữ (`vnd()`, `str()`) do cảnh viết vào `<text>`; gói chỉ trả số.

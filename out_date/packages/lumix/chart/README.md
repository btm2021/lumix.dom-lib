# lumix/chart 0.1.0

Biểu đồ mini trên canvas: cột (màu theo tăng/giảm so với điểm trước), đường, mũi tên xu hướng. Dữ liệu: tối đa 32 điểm số nguyên giữ trong gói; vẽ co giãn giữa min và max của chính chúng (giá vàng lớn vẫn đúng: `muldiv`).

API:
- `chart_setup(points)` (2..32, xoá dữ liệu), `chart_push(v)` (đầy thì bỏ điểm cũ nhất), `chart_set(i, v)`
- `chart_len()`, `chart_last()`, `chart_delta()` (mới nhất trừ điểm trước), `chart_min()`, `chart_max()`
- vẽ (trong `draw()`, màu `Ink` của `lumix/shape`): `chart_bars(x, y, w, h, up, down)`, `chart_line(x, y, w, h, k)`, `chart_trend(x, y, s, up, down, flat)`

Ví dụ:
```
import { chart_setup, chart_push, chart_line } from "lumix/chart";
import { Ink } from "lumix/shape";
function init() { chart_setup(16); }
on("data:gia", () => { chart_push(gia); });
function draw() { clear(#000000); chart_line(0, 8, 96, 56, Ink.cyan); }
```

`push`/`set` tính lại min/max (`draw()` không được ghi biến). Đường: mỗi đoạn vẽ bằng ít `fill` nhất (một đoạn ngang mỗi hàng khi thoải, một đoạn dọc mỗi cột khi dốc).

Chi phí đo (host, 16 điểm): `chart_bars` 90x48 ~1100 bước, `chart_line` 92x48 ~5950 (~60 bước một đoạn fill), `chart_trend` ~230. Cảnh thử `chart-mini.dom` (cột + đường + xu hướng + giá, vẽ lại mỗi giây): tb 130, tối đa 7620 (`budget="12000"`). Trên card (`.dpv`): 3960 B, dịch được.

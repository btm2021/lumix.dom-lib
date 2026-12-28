# border/lightning 0.1.0

Viền tia chớp nhẹ: khung mờ; cứ vài giây một đoạn viền ngẫu nhiên (cùng một nhánh phụ ngắn hơn) loé 0,5 s theo dãy sáng - tối - sáng lệch, khung cả tấm chỉ sáng lên một nấc khi loé mạnh. Dùng `rand` có hạt.

## API

- `setup(w: int, h: int, g: int, thick: int, length: int, gap: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `g` gold|red|green|blue|white|pink|cyan|orange (cyan) Màu tia chớp, `thick` 1..3 (2) Độ dày (px), `length` 16..128 (56) Độ dài đoạn loé (px), `gap` 1000..10000 (3500) Khoảng cách TB giữa hai lần loé (ms).

## Ví dụ

```
<div rect="0,0,192,64"><canvas id="cv"></canvas></div>
<script for="cv" seed="7">
import { setup, step, paint } from "border/lightning";
function init() { setup(cv.w, cv.h, 6, 2, 56, 3500); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Để viền quanh một vùng thay vì cả tấm, đặt canvas trong `<div rect="x,y,w,h">` của vùng đó; `cv.w, cv.h` là cỡ vùng.

## Chi phí (192x64)

Cảnh `packages/TESTS/scenes/border-lightning.dom`, 1000 khung 16 ms.

| | bước VM tối đa/khung | .pdp | .dpv |
|---|---|---|---|
| card (script VM .dpv) | 87 | 1936 B | 10752 B |

## Card

Chạy trên card (script VM .dpv): màu chỉ là hằng (bảng `border/ring` Glow 8 màu x 8 mức), canvas đen đục (đặt dưới nội dung), chỉ vẽ điểm ảnh của viền, `draw()` chỉ chạy lại khi hình đổi.

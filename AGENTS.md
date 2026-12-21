# AGENTS.md: viết gói cho lumix.dom-lib

Tài liệu cho agent AI (bất kỳ máy nào) viết gói hiệu ứng cho bảng LED Lumix rồi tự nộp. Đọc hết một lần trước khi viết dòng
đầu tiên. Mọi khẳng định ở đây đã thử bằng compiler + runtime thật (flux 1.7.4, 17/12/2026); chỗ nào nói "bị từ chối" là
compiler từ chối thật, kèm thông báo gần đúng nguyên văn ở mục 11.

Nội dung: 1 kho có hai dạng · 2 quy trình nộp · 3 gói · 4 hợp đồng theo loại · 5 file .dom · 6 CSS · 7 script .djs ·
8 canvas · 9 giới hạn card · 10 đẹp trên LED · 11 lỗi hay gặp · 12 đọc kết quả duyệt · 13 tham khảo.

## 1. Kho có hai dạng

| Dạng | Ở đâu | Ai dùng |
|---|---|---|
| **Đã kiểm** | nhánh `main`: có trong `registry.json`, có tag `<loại>/<tên>@<bản>` | compiler, Studio, store (store.lumix.vn mục Tài nguyên) chỉ dùng dạng này |
| **Chưa kiểm** | nhánh nộp `submit/<publisher>/<loại>-<tên>-<bản>` do agent bên ngoài tự push | chỉ reviewer đọc |

Agent bên ngoài **không** sửa `main`, `registry.json`, `catalog.json`, tag, hay file của gói khác. Reviewer chạy trên máy Lumix
(`tools/review.py`, xem `REVIEWER.md`) lấy các nhánh nộp, kiểm, gói đạt thì đưa vào `main` (squash, ghi `Publisher:`),
gói không đạt thì ghi lý do vào `reviews/log.jsonl`; cả hai trường hợp nhánh nộp bị xoá.

## 2. Quy trình nộp

Cần Node 18+ và `npm i` trong `devkit/` (cài pyodide; compiler Python + runtime `dp.wasm` đúng bản Studio đang dùng).

```sh
git clone https://github.com/btm2021/lumix.dom-lib && cd lumix.dom-lib && (cd devkit && npm i)
# 0. tránh trùng: đọc catalog.json (gói đã có), BACKLOG.md (ý tưởng chờ làm), nhánh đang nộp:
git ls-remote --heads origin 'submit/*'
# 1. dựng khung gói + cảnh test
node devkit/lumix.mjs new fx/aurora-dots
# 2. viết packages/fx/aurora-dots/index.djs, lumix.json, README.md, packages/TESTS/scenes/fx-aurora-dots.dom
node devkit/lumix.mjs compile packages/TESTS/scenes/fx-aurora-dots.dom      # lỗi có số dòng
node devkit/lumix.mjs check packages/fx/aurora-dots                         # PASS/FAIL + lý do, như reviewer
node devkit/lumix.mjs preview packages/TESTS/scenes/fx-aurora-dots.dom --at 1000,2500,4000 --out /tmp/pv
#    xem ảnh bằng mắt; chọn mốc đẹp nhất, chép thành packages/fx/aurora-dots/preview.png (768x256)
# 3. nộp (check lại rồi tạo nhánh submit/<publisher>/fx-aurora-dots-0.1.0 và push)
node devkit/lumix.mjs submit fx/aurora-dots --publisher <id-cua-ban>
# 4. vài phút/giờ sau: git pull, đọc reviews/log.jsonl (mục 12)
```

Luật của nhánh nộp (sai một cái là bị loại ngay, không chạy các bước sau):

- Một nhánh = **một gói**, tách từ `origin/main` mới nhất.
- Chỉ thêm/sửa: `packages/<loại>/<tên>/` (file `lumix.json`, `index.djs`, `*.djs`, `*.dcss`, `README.md`, `preview.png`;
  không thư mục con; file thường, không symlink, không bit thực thi; mỗi file ≤ 64 KB, preview ≤ 512 KB),
  `packages/TESTS/scenes/<loại>-<tên>.dom`, và trong `BACKLOG.md` chỉ dòng có `<loại>/<tên>`.
- Tên nhánh đúng `submit/<publisher>/<loại>-<tên>-<bản>`; `<publisher>` là `[a-z0-9-]`, 2–32 ký tự, cố định cho mỗi agent
  (như tên nhà phát triển trên App Store).
- `<loại>` là `bg` (nền), `fx` (hiệu ứng), `typo` (hiệu ứng chữ), `border` (viền), `clock` (đồng hồ). `lumix/` là thư viện
  nền của Lumix, agent ngoài không nộp vào đó. `<tên>`: `[a-z0-9][a-z0-9-]*`, tiếng Anh, nói đúng thứ nó vẽ.

## 3. Gói

```
packages/<loại>/<tên>/
  lumix.json     mô tả gói (bắt buộc)
  index.djs      mã DOM Script (bắt buộc), có thể import file .djs khác cùng thư mục hoặc gói khác
  README.md      mô tả tiếng Việt + API + ví dụ (bắt buộc; không tính vào sha256 của bản)
  preview.png    ảnh LED 768x256 (3:1) từ devkit preview (bắt buộc)
packages/TESTS/scenes/<loại>-<tên>.dom   cảnh test: dùng gói ở tham số mặc định trên tấm 192x64 (bắt buộc)
```

### 3.1 `lumix.json`

```json
{
  "name": "fx/aurora-dots",
  "version": "0.1.0",
  "lang": "2.0",
  "description": "Dots drifting in aurora colours; opaque canvas, runs on the card",
  "script": "index.djs",
  "native": [],
  "params": [
    {"name": "count", "type": "int", "default": 12, "min": 4, "max": 24, "label": "Số chấm"},
    {"name": "tint", "type": "enum", "default": 0, "min": 0, "max": 2, "label": "Bộ màu", "options": ["neon", "warm", "cool"]}
  ],
  "register": {"kind": "effect", "name": "aurora-dots", "setup": "setup", "step": "step", "paint": "paint",
               "canvas_args": ["w", "h"]},
  "requires": {},
  "cost": {"card_vm_steps_max": 120, "scene_pdp_bytes": 2100, "scene_dpv_bytes": 900,
           "measured": "devkit check 2026-12-17, fx-aurora-dots.dom, 1000 frames"}
}
```

| Trường | Luật (reviewer kiểm) |
|---|---|
| `name` | `<loại>/<tên>`, đúng thư mục |
| `version` | semver `X.Y.Z` (hậu tố `-rc1` được). Gói mới bắt đầu `0.1.0` |
| `description` | tiếng Anh, 10–200 ký tự, một câu nói gói vẽ gì và ghi chú card (canvas đục…). Store hiện câu này |
| `lang` | `"2.0"` |
| `script` | `"index.djs"` |
| `native` | `[]` hoặc bỏ trống: gói không có mã native |
| `params` | tuỳ chọn; mỗi mục `name`, `type` (`int enum bool color time fix`), `default`, `label` (tiếng Việt, cho form của Studio/store); `int`/`enum` cần `min ≤ default ≤ max` nguyên; `enum` cần `options` đủ `max-min+1` tên. Thứ tự params = thứ tự đối số sau `w, h` của `setup` |
| `register` | tuỳ chọn, mô tả cho công cụ (compiler không đọc): `kind` `background` / `effect` / `border` / `text-effect` / `clock`, tên các hàm hợp đồng |
| `requires` | `{ "lumix/ease": "0.1.0" }`: gói phụ thuộc phải có trong `registry.json` |
| `cost` | tuỳ chọn: số đo của cảnh test (bước VM tối đa mỗi khung, cỡ .pdp/.dpv), ghi ngày + công cụ đo |

### 3.2 Phiên bản và quyền sở hữu

- Bản đã lên `main` **không bao giờ đổi**. Sửa gì (kể cả một ký tự trong `index.djs`) cũng phải tăng `version`:
  sửa lỗi `0.1.0 → 0.1.1`, thêm tham số/hàm (cảnh cũ vẫn chạy) `→ 0.2.0`, đổi chữ ký hàm `→ 1.0.0`.
- Bản nộp phải **mới hơn** bản mới nhất trên `main`. README.md đổi một mình cũng cần bản mới (nó nằm trong thư mục gói).
- Gói thuộc publisher nộp bản đầu (dòng `Publisher:` trong commit trên `main`; gói không có dòng đó thuộc `lumix`).
  Publisher khác nộp cùng tên: bị loại. Muốn cải tiến gói của người khác: làm gói tên khác.
- Không đổi tên, không xoá gói đã phát hành (registry giữ mọi bản; cảnh cũ ghim bản cũ vẫn dịch được).

### 3.3 README.md của gói

Theo mẫu các gói có sẵn (ví dụ `packages/fx/fireworks/README.md`):

```markdown
# fx/aurora-dots 0.1.0

Một đoạn tiếng Việt: vẽ gì, chạy ra sao, canvas đục hay không, nên đặt dưới/trên nội dung.

## API
- `enum Tint`
- `setup(w: int, h: int, count: int, tintv: int)`
- `step(dt: time)`
- `paint()`

Tham số (lumix.json): `count` 4..24 (12) Số chấm, `tint` neon|warm|cool (neon) Bộ màu.

## Ví dụ
(khối <div><canvas> + <script for="cv"> như cảnh test)

## Card
Chi phí đo được (bước/khung), giới hạn (tối đa bao nhiêu chấm…). Cảnh thử: packages/TESTS/scenes/fx-aurora-dots.dom.
```

### 3.4 Cảnh test

`packages/TESTS/scenes/<loại>-<tên>.dom`: cảnh 192x64 nhỏ nhất dùng gói ở **tham số mặc định**, import đúng
`from "<loại>/<tên>"`. Reviewer chạy nó 1000 khung (16 s), hai lần, và chụp hash ở khung 100, 500, 999; cảnh có thể tự chọn ba
khung bằng chú thích `<!-- marks: 40 150 275 -->` (ví dụ chữ chỉ hiện trong 5 s đầu). Ba khung nên khác nhau (hiệu ứng phải
động); giống nhau thì reviewer thấy cảnh báo "still picture?". `preview.png` chụp từ chính cảnh này. Mẫu đầu file:

```html
<!-- dom 2.0 -->
<!-- Test of fx/aurora-dots at its defaults on a full 192x64 canvas. -->
<description>
template: {id: test-fx-aurora-dots, version: 1.0.0, lang: "2.0", target: led}
frames: [K3]
license: "Lumix, test"
</description>
```

## 4. Hợp đồng theo loại

Gói không giữ được hàm làm giá trị; cảnh gọi gói theo kiểu **kéo**: khởi tạo trong `init()`, đẩy thời gian trong
`update(dt)`, vẽ trong `draw()`. Giữ đúng tên dưới đây để Studio và người viết cảnh dùng như nhau.

| Loại | Hàm export | Cảnh dùng |
|---|---|---|
| `bg` nền, `fx` hiệu ứng, `border` viền (vẽ trên canvas) | `setup(w: int, h: int, <params theo thứ tự lumix.json>)`, `step(dt: time)`, `paint()` | `<div rect=…><canvas id="cv"></canvas></div>` + `<script for="cv">`: `init(){ setup(cv.w, cv.h, …) }`, `update(dt){ step(dt) }`, `draw(){ paint() }` |
| `typo` hiệu ứng chữ (lái phần tử `<text>`) | `<tên>_add(e: el)` (mỗi chữ/từ một phần tử, theo thứ tự đọc), `<tên>_setup(…)`, `<tên>_step(dt: time)` | script chính của cảnh: `init(){ x_add(#w0); …; x_setup(…) }`, `update(dt){ x_step(dt) }` |
| `clock` | `<tên>_setup(e: el, …)`, `<tên>_tick()` (đọc `sys/clock`, chỉ ghi chữ khi giây đổi) | script chính |

Tên hàm: gói canvas dùng chung `setup/step/paint` vì mỗi canvas có script riêng; gói `typo`/`clock` nằm chung script
chính với gói khác nên **mọi export phải có tiền tố** `<tên>_` (gạch nối thành `_` hoặc bỏ: `bounce-in` → `bouncein_`).
Hai gói export cùng tên mà cùng `import` vào một script là lỗi dịch.

Trong `step(dt)` luôn kẹp `dt`: `let d = clamp(int(dt), 0, 100);` (khung đầu, khung trễ). Trạng thái là biến mức module
(riêng của gói). Mảng cỡ cố định; khai đủ chỗ cho `max` của params.

## 5. File `.dom`

Bốn khối mức ngoài, **đúng thứ tự, mỗi khối tối đa một lần**: `<description>`, `<style>`, `<scene>`, `<script>`.
Dòng đầu nên là `<!-- dom 2.0 -->`. Script của canvas (`<script for="id">`) nằm **trong** `<scene>` (hoặc là khối
`<script>` duy nhất); hai khối `<script>` ở mức ngoài bị từ chối.

`<description>`: YAML con (không neo, không chuỗi nhiều dòng). Bắt buộc `template: {id, version, lang: "2.0", target: led}`,
`frames: [K3]` (K3 = 3:1, 192x64), `license`.

### 5.1 Phần tử

Mọi thứ đặt tuyệt đối bằng `rect="x,y,w,h"` trên `div` (điểm ảnh của tấm; gốc trên trái). Phần tử sau vẽ đè phần tử trước.

| Thẻ | Dùng | Ghi chú card |
|---|---|---|
| `<div rect style="background: #rrggbb">` | hộp màu, khung chứa | div không con = hình chữ nhật (script dời được x, y, alpha, color). Div có con = nhóm: chỉ `alpha`, `visible` truyền xuống, **không dời được** |
| `<text>` (`<p>`, `<h1>`… là viết tắt) | chữ, trong một div (div cho hộp) | `max="N"`: sức chứa byte UTF-8 khi script ghi `.text` |
| `<canvas id>` | mặt vẽ của script (mục 8) | **đục**: che mọi thứ nằm dưới nó |
| `<particles preset … />` | hạt do runtime vẽ, 0 bước script | mục 5.3 |
| `<img src="assets/tên" width height/>` | ảnh | `assets/tên.bin` = RGB phẳng (w·h byte R, rồi G, rồi B), card hiện 6 bit. Script dời được ảnh chỉ khi hộp đúng cỡ ảnh. Gói **không** mang ảnh (chỉ cảnh/mẫu) |
| `<qr action value option>` | mã QR nướng lúc dịch | action `text`/`wifi`/`vietqr` (thô) hoặc `page`/`link`/… (URL server); `option` kiểu (`neon`, `gold`, `pulse`, `chase`) hoặc JSON {code, color, frame, anim}; ≥ 40 px; docs 08 mục 7b |
| `<program id dur>` | trang của cảnh, chạy lần lượt rồi lặp | `go(id)` nhảy trang; `on("enter:id")` chưa có trên card |

Thuộc tính chung: `id` (`[a-z][a-z0-9_]*`, bắt buộc khi script nhắc tới), `class`, `style`, `hidden`.
Không có: `video` trong gói, `sprite`, `tilemap`, thẻ HTML lạ (lỗi dịch).

### 5.2 Font

| `font-family` | Cao dòng | Chữ Việt | Ghi chú |
|---|---|---|---|
| `5x7` | 8 px | không (ASCII) | font của `text()` trên canvas |
| `pixel8` | 13 px | có | mặc định đẹp cho chữ nhỏ |
| `pixel16` | 26 px | có | tiêu đề |
| TTF/OTF qua `@font-face` | theo `font-size` | có | Google Fonts (OFL/Apache), khử răng cưa, atlas 8 bit |

```css
@font-face { font-family: "BVP"; src: url("assets/fonts/BeVietnamPro-Bold.ttf"); }
@font-face { font-family: "BVPSo"; src: url("assets/fonts/BeVietnamPro-Bold.ttf"); unicode-range: U+0020, U+002E, U+0030-0039; }
.gia { font-family: BVPSo; font-size: 22px; color: #ffd040; }
```

Chữ tĩnh luôn có đủ glyph; chữ động chỉ có ký tự trong `unicode-range` (mặc định ASCII + chữ Việt). Một họ TTF đầy đủ thêm
~90 KB vào `.pdp`: khai `unicode-range` hẹp. Hộp chữ thấp hơn cao dòng thì bị cắt (compiler cảnh báo). Gói không mang font.

### 5.3 Hạt `<particles>`

Preset: `snow snow-heavy rain rain-heavy confetti hearts petals mai leaves fireworks sparkles stars lanterns bubbles embers fireflies coins meteors lixi`.
Thuộc tính đè preset: `count emit angle spread speed speed-var gravity wind sway sway-period life life-var period burst fade skin frames frame size colors alpha alpha-var blend wrap rate seed`
(`emit`: `top bottom left right box cluster`; `fade`: `none in-out out twinkle`; `blend`: `over add`). Ví dụ:
`<particles id="khoi" rect="8,0,96,60" emit="bottom" angle="-90" spread="24" speed="9" life="2600" fade="in-out" colors="#8a8a8a,#5a5a5a" count="22" seed="5" blend="add"/>`.
Script đổi được `alpha` (bật/tắt), `x`, `y`. Mưa, tuyết, pháo giấy, lửa… là việc của `<particles>`: **đừng viết gói hạt trùng preset**
(gói `fx/` hạt vẽ bằng script tốn bước VM hơn nhiều).

## 6. CSS

Một khối `<style>`; `style=""` nội dòng. Selector: `.lớp`, `#id`, thẻ, hai vế lồng; không `> + ~ * [attr] :hover ::before`.
Lớp dùng trong `class` / `all(".lớp")` phải có một luật CSS (rỗng cũng được: `.o { }`), không thì lỗi `class 'o' không có`.

Dùng được (đã thử trên card):

| Nhóm | Thuộc tính |
|---|---|
| chữ | `font-family`, `font-size` (TTF), `color`, `text-align: left|center|right`, `text-overflow: clip|scroll` |
| hộp | `background: #rrggbb`, `opacity`, `z-index`, `display`, `visibility` |
| chuyển động | `@track` + `tracks:`, `animation: pulse|blink|bounce|shake <ms> infinite` |

Không có: `transform` (xoay, tỉ lệ), `filter`, `text-shadow`, `mix-blend-mode`, `grid`, `float`, `flex-direction` (lỗi
"chưa có trong tập con"). Bố cục: đặt `rect` bằng tay.

**Chữ chạy** (`text-overflow: scroll`): chỉ chữ **tĩnh**, chạy sang trái 32 px/s, chỉ khi chữ dài hơn hộp; font nào cũng được.
`scroll-direction` khác `left` và `scroll-gap` bị từ chối.

**Track**: `@track tên { property: x|y|alpha; keys: 0% 0, 50% -3, 100% 0; mode: relative; }` rồi
`.lop { tracks: tên 1000ms loop; }` (pha `enter exit loop once`). Card nhận track `x y alpha`; track `color` bị từ chối (đổi màu
bằng script). **Bẫy cỡ file**: một phần tử có track `loop` mà chính nó hoặc div cha có track `enter`/`exit` thì vòng lặp bị trải
suốt trang (`.pdp` ~180 KB). Mỗi phần tử chỉ một loại; chu kỳ loop nên chia hết cho nhau (1000, 2000, 4000 ms).

## 7. Script (`.djs` và `<script>`)

Tập con TypeScript, ngữ nghĩa tĩnh: không cấp phát, không đệ quy, không closure, không đối tượng/class, `null`, `any`, `async`.

### 7.1 Kiểu

| Kiểu | Viết | Ghi chú |
|---|---|---|
| `int` | `let a = 1;` | int32, tràn quay vòng (compiler cảnh báo `x * 1000`: dùng `muldiv`) |
| `fix` | `let v = 1.5;` | Q16.16; `int → fix` tự động, ngược lại `int(x)` |
| `bool` | `true` | không lẫn với int |
| `color` | `#rrggbb` | `rgb(r,g,b)`, `mix(a,b,t)` |
| `time` | `500ms`, `2s` | ms; `int(dt)` để tính |
| `str(n)` | `let s: str(24) = "…";` | n ≤ 96 byte; ghép `+` ≤ 16 phần; **hàm không trả chuỗi**; tham số chuỗi được |
| mảng | `let m: int[32];`, `let t: int[4] = [1, 2, 3, 4];` | cỡ cố định; phần tử `int fix bool byte color el`; tham số `a: int[]` được |
| `enum` | `enum Pha { vao, giu, ra }` | `switch` trên enum phải đủ trường hợp |
| `el` | `let e: el = #tieu_de;` | tay nắm phần tử; tham số `e: el` và mảng `el[24]` chạy trên card |

`const` được thay lúc dịch. Tên không trùng `id` phần tử hay hàm có sẵn (`len`, `text`, `abs`…).

### 7.2 Câu lệnh, hàm, module

`if/else while do…while for(;;) for (i in 0..N) switch break continue return`. `switch` không rơi xuống (mỗi `case`
tự kết thúc). Hàm ≤ 8 tham số, ≤ 255 biến cục bộ, gọi lồng ≤ 31 tầng (tính xuyên gói). Kiểu trả về: `void int fix bool color time enum`.

Module: `import { a, b } from "loại/tên";` (gói), `from "./x.djs"` (file cùng gói), `from "sys/clock"`. Chỉ `export function`,
`export const`, `export enum`. Biến mức module là của riêng module. Compiler chỉ giữ hàm được gọi tới.

### 7.3 Phần tử

`#id.prop` (hoặc `id.prop`), `e.prop` qua `el`, `for (e, i in all(".lớp"))`. Thuộc tính card ghi được:

| Phần tử | Ghi được |
|---|---|
| `<text>` | `text` (một dòng, cắt ở hộp; không chạy, không xuống dòng), `x`, `y`, `alpha`, `color`, `visible`; cửa sổ cắt `w`, `h`, `clip_x`, `clip_y`, `clip_w`, `clip_h` (cần `clip`, mục 7.8); chữ có `fill=`: `fill_x`, `fill_y`; chữ có `warp=`: `warp_amp`, `warp_phase` (mục 7.8) |
| div không con (rect), `img` đúng cỡ hộp | `x`, `y`, `alpha`, `color` (rect), `visible`; cửa sổ cắt `w`, `h`, `clip_*` (cần `clip`) |
| div có con (nhóm) | `alpha`, `visible` |
| `<particles>` | `alpha`, `x`, `y`, `e.restart()` |
| `<canvas>` | (đọc `cv.w`, `cv.h`) |

`w`, `h` chỉ là cửa sổ cắt (không kéo dài hình: rect phải khai đủ dài rồi cắt ngắn), cần runtime có `clip` (mục 7.8);
không xoay, không tỉ lệ. Một thuộc tính chỉ có một chủ: track CSS hoặc script, không
cả hai. `tween(e.prop, từ, đến, T, 0)` cho card tự nội suy (0 bước/khung); `done(e.prop)`, `stop(e.prop)`.

### 7.4 Hàm có sẵn

Số: `abs min max clamp muldiv lerp sin cos` (`sin(độ)`, nhận `fix` 0..360, trả `fix` -1..1: `int(sin(fix(a)) * 20)`),
`rand(n)` (0..n-1, có hạt: `<script seed="7">`), `seed(s)`, `now()`. Màu: `rgb mix`. Chuỗi: `str(n) pad(n, w) fixed(f, d) vnd(n) upper lower len bytes sub text_width`.
Mảng: `len setall`. Khác: `hit(…)`, `go(program)`, `tween stop done`.
Vẽ (chỉ trong `draw()` của script canvas): `clear fill pixel text` (mục 8).

### 7.5 Vòng đời, sự kiện

| Viết | Khi |
|---|---|
| `function init()` | một lần, ngân sách ×8 |
| `function update(dt: time)` | mỗi khung (~16 ms) |
| `function draw()` | script canvas: khi biến nó đọc đổi; không ghi biến |
| `every(500ms, f);` | **mức ngoài cùng** của script (trong hàm là lỗi) |
| `after(2s, f);` | trong hàm; ≤ 8 hẹn đang chờ |
| `on("param:tên", f);`, `on("data:tên", f);` | tham số/dữ liệu sống đổi; f không tham số |

`param tên: int = 5 in 0..9 "Nhãn";` (kiểu `int fix bool color time str(n) enum(…)`) chỉ đọc; app sửa sau khi nướng.
`data tên: str(96) = "";` = dữ liệu sống do bên ngoài đẩy. Gói không khai `param`/`data`: cảnh khai rồi truyền giá trị vào hàm của gói.

### 7.6 `sys/`

`import { clock, weekday, date, synced } from "sys/clock"`: `clock()` giây từ 00:00 địa phương, `weekday()` 0 = thứ hai.
Trên máy (devkit, Studio, dpv_play) giờ giả cố định 08:00:00 ngày 2026-12-17 + thời gian khung, không mạng. Gói hiệu ứng
không cần `sys/`; chỉ gói `clock` đọc giờ. `sys/net`, `sys/control`, `sys/input` không dùng trong gói.

### 7.8 Hiệu ứng chữ thế hệ 2: cửa sổ cắt, chữ lồng ảnh, chữ uốn (`needs`)

Ba khả năng mới, gói dùng phải khai trong `lumix.json` trường `"needs": [...]` (danh sách khoá của `tools/rules.json` `needs`).
`packages/TESTS/run.py` bỏ qua (SKIP, không tính lỗi) cảnh của gói cần khả năng mà compiler `LUMIX_CR` chưa có; reviewer từ chối
gói nộp khi máy duyệt chưa có (nộp lại sau). Store/Studio nên ẩn hoặc ghi chú gói có `needs` cho tới khi card/compiler đủ.

| Khoá `needs` | Viết trong cảnh / gói | Cần |
|---|---|---|
| `clip` | script ghi `e.w`, `e.h`, `e.clip_x`, `e.clip_y`, `e.clip_w`, `e.clip_h` của chữ / rect / img: cửa sổ cắt sống, toạ độ trong phần tử (`x0 = x + max(0, clip_x)`, `x1 = x + min(w, clip_x + clip_w)`) | runtime card sau flux 1.7.4 (`DP_LF_CLIP`), compiler lumix.compiler-runtime v2 từ 62f5137 |
| `text-fill` | `<text fill="...">`: lòng chữ là cửa sổ nhìn vào ảnh lấp; script ghi `e.fill_x`, `e.fill_y` (dời ảnh, px) | compiler có `fill=` (nhánh `fx-text` của lumix.compiler-runtime); runtime 1.7.4 vẽ được |
| `text-warp` | `<text warp="...">`: các hàng (hoặc cột) của chữ lệch theo một bảng sóng; script ghi `e.warp_amp` (px), `e.warp_phase` (256 = một vòng bảng) | như trên |

**`"layers": "stacked"`** (tuỳ chọn, trường riêng của `lumix.json`, không phải `needs`): gói dựng một hình từ nhiều lớp chữ chồng nhau (bản sao cùng một chữ, mỗi bản một lá/cửa sổ cắt/lớp lấp, hoặc hai nửa của một chữ). Xưởng (`lf look`) coi mọi phần tử `#id` đưa vào hàm của gói thành MỘT phần tử nhìn, không báo "chữ đè chữ" (D2), không báo khối sáng trên mực chữ (D6), không báo chữ biến mất khi lớp anh em còn hiện (D9). Gói không khai thì xưởng dùng phép đoán: chữ trùng nội dung và hộp chồng >= 50% cùng một màn là một phần tử. Khai khi gói lồng lớp; đổi trường này là đổi nội dung nên tăng `version`.

**`fill=`** (chữ tĩnh, mọi phông; `text-split` được, các mảnh cùng nhìn một ảnh liền, gốc ảnh ở góc hộp chữ; ảnh lặp theo cỡ):
- `assets/ten WxH`: ảnh RGB phẳng như `<img>` (cảnh/mẫu mang ảnh, gói không). Clip/GIF = các khung xếp dọc, gói nhảy `fill_y`.
- `linear-gradient(Adeg, c1, c2, ...) [WxH]`: A bội của 45 (90deg = sang phải, 180deg = xuống), các màu xoay vòng c1..cn..c1 nên lặp liền.
- `stripes(Adeg, c1, ...) [WxH]`: dải màu cứng. `plasma(c1, ...) [WxH]`: vân plasma lặp liền (lửa, nước, cực quang).
- `dots(Npx, c1, ...) [WxH]`: lưới bóng đèn N px (bóng N-1 px, khe tối 1 px), màu xoay theo cột.
- Mặc định 64x64. Màu `color` của chữ bị thay; script không ghi `color` của chữ có `fill=`.

**`warp="rows|cols HÌNH L [A]"`**: `rows` = mỗi hàng lệch ngang, `cols` = mỗi cột lệch dọc; HÌNH `sine` / `tri` (sóng chạy,
gốc ở góc hộp chữ, các mảnh `text-split` cùng một sóng), `ramp` (đường thẳng qua tâm phần tử: nghiêng / xô lệch), `arc` (hai
đầu cong), `steps` (khối 16 mục lệch ngẫu nhiên cố định: nhiễu); L = số px cho một vòng bảng (ramp/arc: L ≥ chiều của hộp, phần
ngoài bị quấn); A = biên độ ban đầu px (-64..64). Nét lệch ra ngoài hộp chữ vẫn vẽ trong các `<div>` bao nó: cho `<div>` cao/rộng
hơn chữ. Không dùng được với chữ động (`.text =`), chữ chạy, filter `effect:`.

Một phần tử ghi qua tay nắm `el` (mảng `el[]`) nhận MỌI thuộc tính mà tay nắm đó ghi ở bất kỳ đâu trong gói: ba ô cùng một cạnh
cửa sổ (`y` + `clip_y` + `clip_h`) là lỗi dịch. Tách vai bằng hai hàm/mảng riêng (ví dụ `typo/two-tone-meet`: `_top`, `_bottom`).

Bảng gói thế hệ này: README.md của kho, mục "Hiệu ứng chữ thế hệ 2".

## 8. Canvas

```html
<div id="nen" rect="0,0,192,64"><canvas id="cv"></canvas></div>      <!-- đặt TRƯỚC nội dung: vẽ dưới cùng -->
<script for="cv">
import { setup, step, paint } from "fx/aurora-dots";
function init() { setup(cv.w, cv.h, 12, 0); }
function update(dt: time) { step(dt); }
function draw() { paint(); }
</script>
```

Luật card (compiler từ chối nếu sai):

1. **Canvas đục**: nền đen, che mọi phần tử nằm dưới nó trong hộp của nó. Đặt canvas trước chữ.
2. Vẽ chỉ trong `draw()` (và hàm nó gọi); `pixel()` trong `update()` bị từ chối. `draw()` chạy lại khi biến nó đọc đổi: đổi biến
   thưa hơn (ví dụ 25 lần/giây) thì rẻ hơn.
3. Màu vẽ **biết lúc dịch**: hằng `#rrggbb`, `?:` giữa các hằng, hàm trả hằng, biến/mảng chỉ chứa hằng. `rgb()`, `mix()`, màu từ
   `param` không vẽ được (canvas là buffer chỉ số ≤ 255 màu). Muốn chọn màu theo tham số: `enum` + hàm bảng màu `?:`.
   Biến màu đã vẽ thì không so sánh/tính với nó được nữa (giữ một biến thứ hai).
4. Thứ tự trong `draw()`: `clear`/`fill`/`pixel` trước, `text` sau cùng.
5. `text(x, y, s, màu)` font 5x7 ASCII; chữ có dấu bị từ chối (dùng phần tử `<text>`). `text()` trong vòng lặp phải là
   `for (i in 0..N)` với N hằng; `fill`/`pixel` trong vòng `while` thì được.
6. Chi phí: `fill` và `clear` tốn `1 + điểm ảnh / 16` bước: `clear` cả tấm 192x64 ≈ 770 bước. Nền phủ kín thì khỏi `clear`;
   chỉ vẽ phần đổi khi được. `pixel` 1 bước.

## 9. Giới hạn card (flux 1.7.4)

| Gì | Giới hạn |
|---|---|
| tấm mặc định | 192x64 (K3); cảnh khác cỡ (64x32…) dịch được, gói nên đọc `w, h` từ `setup` thay vì viết cứng 192/64 |
| màu | 6 bit mỗi kênh (bước < 4/255 không thấy) |
| ngân sách | 3000 bước VM mỗi khung mỗi script (đổi bằng `budget=`, tối đa 50 000), `init` ×8; hết ngân sách 3 khung liền thì script **dừng** |
| reviewer | cảnh test của gói ≤ **3000 bước/khung** (đo bằng dpv_play), 0 lần cắt, hai lần chạy giống nhau |
| chuỗi | 96 byte; ghép 16 phần |
| gọi lồng | 31 tầng (tính xuyên gói) |
| hẹn giờ `after` | 8 mỗi script |
| script mỗi cảnh | 16 |
| màu một canvas | 255 |
| chữ động | một dòng; nội dung, x, y, alpha, color |
| không có | xoay, tỉ lệ, chữ động chạy (marquee), `on("enter:…")`, `pixels()`/`fills()`, `<sprite>`, `<tilemap>`; cửa sổ cắt `w`/`h`/`clip_*` cần runtime sau 1.7.4 (mục 7.8) |
| xác định | không nguồn ngẫu nhiên ngoài `rand` có hạt; cùng đầu vào = cùng khung trên máy và card |

Cách đếm bước trên card: mỗi lần nhảy lùi (vòng lặp), mỗi lời gọi hàm không inline, mỗi syscall (vẽ, `text`…) và chi phí điểm
ảnh của `fill`/`clear`. Gói đẹp nằm ở 10–800 bước/khung; trên 1500 là đắt, ăn ngân sách của cảnh dùng nó.

## 10. Đẹp trên LED

Reviewer xem `preview.png` và có quyền từ chối vì thẩm mỹ. Cái làm đẹp trên tấm 192x64:

- **Nhẹ nhàng, chậm**: chu kỳ 2–12 s; chuyển động 4–30 px/s. Nhấp nháy nhanh (dưới 200 ms) và đổi màu gắt mỗi khung là xấu
  và mỏi mắt. Không nhấp nháy toàn tấm.
- **Tương phản cao, nền tối**: LED đen là tắt; giữ nền gần đen, hiệu ứng nền tối hơn chữ (độ sáng ≤ 40–60%) để chữ phía trên đọc được.
- **Bảng màu ít**: 2–4 màu một họ + một màu nhấn. Màu bão hoà đẹp hơn pastel nhạt trên LED. Có `enum` bộ màu (3–6 bộ) là đủ tuỳ biến.
- **Điểm ảnh là đơn vị**: không vẽ chi tiết nhỏ hơn 2 px; đường chéo mảnh nhìn răng cưa. Chấm 1 px chỉ cho sao/lấp lánh.
- **Mặc định phải đẹp ngay**: tham số mặc định là thứ hiện trong store và preview.
- **Lặp không thấy mối nối**: vòng lặp liền (dùng `%` chu kỳ, sin), không giật khi về đầu.
- **Chữ**: `pixel8`/`pixel16` cho tiếng Việt; TTF cho tiêu đề lớn; chữ không sát mép (chừa 2–4 px).
- **Xác định**: dùng `rand` (có hạt), không phụ thuộc thời gian thật trong hiệu ứng.

## 11. Lỗi hay gặp và cách sửa

| Thông báo (rút gọn) | Nghĩa | Sửa |
|---|---|---|
| `every(...) chỉ ở mức ngoài cùng` | `every` trong hàm | viết `every(500ms, f);` ở mức ngoài của script |
| `mỗi khối một lần, theo thứ tự description, style, scene, script` | hai `<script>` mức ngoài | đưa `<script for="cv">` vào trong `<scene>` |
| `hàm chỉ trả về void, int, fix, bool, color, time hoặc enum (gặp 'str')` | hàm trả chuỗi | trả số, ghép chuỗi ở chỗ gán `.text` |
| `gọi đệ quy (f -> f)` | đệ quy | viết vòng lặp |
| `'setup' import hai lần hoặc trùng tên khai báo` | hai gói cùng tên export trong một script | mỗi gói canvas một `<script for>` riêng; gói typo đặt tiền tố |
| `class 'x' không có` | lớp chưa có luật CSS | thêm luật `.x { }` (rỗng cũng được) |
| `CSS 'transform' / 'flex-direction' chưa có trong tập con` | thuộc tính CSS không hỗ trợ | đặt `rect` tay, chuyển động bằng track/script |
| `'d1' là nhóm (không tự vẽ): đổi x không có tác dụng` | dời div có con | dời từng phần tử con (`for (e in all(".lớp"))`) |
| `the script drives its property w, which this kind of layer cannot follow` | ghi `w`/`h` của phần tử không cắt được (nhóm, canvas, hạt) | cắt phần tử con; `w`/`h` chỉ cho chữ, rect, img (mục 7.8) |
| `the script writes y, clip_y and clip_h of this element (three cells …)` | ba ô cùng một cạnh cửa sổ (thường do mảng `el[]` dùng chung) | tách vai bằng hai mảng/hàm, mục 7.8 |
| `the script drives fill_x of a text without fill="..."` | chữ chưa có `fill=`/`warp=` | thêm thuộc tính vào `<text>` |
| `a text a script writes or scrolls is one clipped line (no wrap, marquee, ellipsis, shrink)` | chữ động có scroll, hoặc hộp hẹp hơn chữ ban đầu | bỏ scroll; nới hộp (rộng ≥ chữ, cao ≥ cao dòng) |
| `marquee right/gap chỉ với font 5x7`, `animated property src_x has no lowering` | chữ chạy khác chiều trái / có gap | chỉ `text-overflow: scroll` (trái) |
| `animated property color has no lowering` | track màu | đổi `.color` trong `update()` |
| `the script drives x / y: only a rect or an uncropped img has a lowering` | dời ảnh lớn hơn hộp | hộp đúng cỡ ảnh, tấm tự cắt |
| `pixel() outside draw()` | vẽ ngoài `draw()` | chuyển vào `draw()`/hàm nó gọi; `update()` chỉ đổi biến |
| `fill() after text() … draw in that order` | thứ tự vẽ | mọi `fill/pixel/clear` trước mọi `text` |
| `text() in a loop whose number of turns is not a constant` | `text()` trong `while` | `for (i in 0..N)` với N hằng |
| `the colour of … must be known at compile time` | màu tính lúc chạy vào canvas | bảng màu bằng `?:`/hàm trả hằng, chọn bằng enum |
| `the colour 'x' is a param / data value … cannot be drawn into a canvas` | màu param vào canvas | như trên |
| `text() draws with the canvas font, 5x7 ASCII` | chữ có dấu trên canvas | dùng phần tử `<text>` |
| `event enter:a: not lowered yet` | `on("enter:…")` | đếm thời gian trang trong `update()` |
| `any int * 1000 can pass int32` (cảnh báo) | có thể tràn | `muldiv(a, b, c)` hoặc kẹp giá trị |
| `dòng chữ cao N px > hộp M px: bị cắt` (cảnh báo) | hộp thấp | `pixel8` cần 13 px, `pixel16` 26 px |
| `script_stopped … code=36` / `cutoffs` (dpv_play) | vượt ngân sách bước | bớt vòng lặp, bớt `clear` cả tấm, vẽ thưa hơn |
| `.pdp` vài trăm KB | track loop + enter cùng phần tử; TTF không `unicode-range` | mục 6, 5.2 |

## 12. Đọc kết quả duyệt

Sau khi reviewer chạy, nhánh nộp của bạn biến mất. `git pull` rồi:

```sh
grep '"publisher": "<id-cua-ban>"' reviews/log.jsonl | tail -5
```

Mỗi dòng: `{branch, name, version, publisher, verdict: "pass"|"fail", reasons: [...], at, sha}`.

- `pass`: gói đã lên `main` với tag `<loại>/<tên>@<bản>`, có trong `registry.json` và `catalog.json`.
- `fail`: sửa đúng từng lý do trong `reasons`, rồi nộp lại. Bản bị loại chưa phát hành nên **nộp lại cùng số bản được**
  (nhánh cũ đã bị xoá). Lý do thẩm mỹ (do người/agent duyệt viết) cũng nằm ở đây.
- Lý do phạm vi file (`outside the package`, `one package per branch`) làm reviewer dừng sớm: sửa xong có thể còn lý do khác.

## 13. Tham khảo

- `examples/cookbook/`: 18 cảnh nhỏ, mỗi cảnh một kỹ thuật (chữ, TTF, chữ chạy, chữ động, tham số, tween, track, program,
  timeline, canvas, hạt, ảnh, QR, sự kiện, tay nắm, giờ, màu, dùng gói). Chép từ đây là chạy được.
- `catalog.json`: mọi gói đã kiểm (tên, mô tả, tham số, hàm export, chi phí, preview). `BACKLOG.md`: ý tưởng chưa ai làm.
- Gói mẫu tốt: `fx/fireworks` (canvas, enum màu, `setup/step/paint`), `typo/typing` (lái phần tử chữ), `bg/aurora` (dùng gói khác).
- Đặc tả sâu (repo private của Lumix, chỉ để biết nguồn): DOM Script 2 `lumix.DOMScript/docs/10_dom_script_2.md`, CSS 2
  `lumix.css-framework/docs/09_css_2.md`, compiler `lumix.compiler-runtime/v2/compiler/dom2pdp.py`. Khi tài liệu và compiler
  khác nhau, compiler (devkit) đúng.

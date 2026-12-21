# typo/misprint-snap 0.2.0

Một dòng chữ được vẽ thành ba lớp mực (ba phần tử `<text>` cùng chữ, khác màu) như tờ in lụa lệch bản. Lớp 0 lao vào từ trái, lớp 1 từ phải, lớp 2 từ dưới; đứng lệch nhau `gap` px; rồi cả ba trượt về một điểm theo ease-out nhưng làm tròn theo bậc 2 px như điểm ảnh game cũ; khi khít thì chớp trắng 120 ms, lớp trên đổi sang màu chủ, hai lớp dưới lệch 1 px luân phiên mỗi 3 s. Tối đa bốn dấu chữ thập căn bản (`misprintsnap_mark`) chớp hai nhịp lúc khít rồi nhịp chậm.

## API

- `misprintsnap_add(e: el)`: gọi theo nhóm ba (lớp dưới trước, lớp trên cùng sau); tối đa ba nhóm = ba từ, phần tử thứ i là lớp i mod 3. Mỗi nhóm lao vào và về khít cùng lúc. Mỗi `<text>` đặt trong một `<div>` bằng cả tấm để chữ trượt vào từ mép (hộp cắt nội dung ở mép hộp).
- `misprintsnap_mark(e: el)`: tối đa 4 phần tử dấu căn (bắt đầu tối).
- `misprintsnap_setup(gap, hold, period, tint, reach)` từ `init()`.
- `misprintsnap_step(dt: time)` từ `update()`.

Tham số: `gap` 2..16 (8) độ lệch; `hold` 0..20000 ms (600) thời gian đứng lệch trước khi về khít (khít lúc 400 + hold ms); `period` 4000..60000 ms (30000); `tint` 0..2 (bộ mực hồng-lam-vàng / cam-lục-vàng / lơ-hồng-vàng); `reach` 16..160 px (96) quãng lao vào. Chữ cần `text-overflow: clip`. Chừa `gap` px mỗi bên chữ.

## Ví dụ

Xem `packages/TESTS/scenes/typo-misprint-snap.dom`.

## Card

7 bước VM mỗi khung. Cảnh thử: `.pdp` 13 KB (chữ oswald 44), `.dpv` 2 KB.

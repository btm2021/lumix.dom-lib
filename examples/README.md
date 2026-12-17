# Cảnh mẫu ghép nhiều lib

Bốn cảnh DOM 2 cho bảng 192x64, mỗi cảnh dùng ít nhất 3 lib của `packages/`. Chữ tiếng Việt có dấu chỉ ở phần tử
`<text>` (font pixel8 / pixel16); chữ vẽ trên canvas là font 5x7 ASCII.

| Cảnh | Làm gì | Lib |
|---|---|---|
| `gia-vang.dom` | Bảng giá vàng: viền vàng chạy, tiêu đề "GIA VANG SJC" nảy vào rồi chạy gradient, giá Mua vào / Bán ra đếm nhảy định dạng VND, mỗi 6 s đổi theo bảng biến động có sẵn kèm mũi tên tăng/giảm và màu giá, hạt `coins` góc phải dưới | border/rainbow, lumix/text, lumix/icon, lumix/shape (Ink), `<particles preset="coins">` |
| `dong-ho-lich.dom` | Đồng hồ số lật HH:MM + giây 7 đoạn, icon thời tiết (nắng 6-18 h, mây ban đêm: chưa có nguồn thời tiết), nhiệt độ card ("--°C" khi không đo được), thứ, ngày dương, âm lịch; nền hạt `stars` | lumix/clock, lumix/calendar, lumix/device, lumix/icon, lumix/shape, `<particles preset="stars">` |
| `dem-nguoc-tet.dom` | Đếm ngược tới mùng 1 Tết Đinh Mùi (2027-02-06 00:00): ngày : giờ : phút : giây 7 đoạn, tiêu đề thở sáng đổi màu vàng-đỏ, tới giờ hiện "Chúc Mừng Năm Mới!"; pháo hoa phía sau, lì xì rơi hai bên | lumix/countdown, lumix/format, lumix/clock (clk_seg2), lumix/text, `<particles preset="fireworks">`, `<particles preset="lixi">` |
| `khai-truong.dom` | Quảng cáo 3 trang x 4 s: KHAI TRƯƠNG (hạt confetti), GIẢM 50% (nhãn SALE và -50%), QUÉT MÃ (mã QR có ngoặc góc thở và đèn chạy); thanh tiến độ, đổi trang wipe / iris / curtain | lumix/timeline, lumix/ease, lumix/transition, lumix/shape, lumix/qr, `<particles preset="confetti">` |

## Build

```sh
python3 -I -B examples/build.py                 # mọi cảnh -> /private/tmp/claude-501/s/742001123062/scratchpad/scn
python3 -I -B examples/build.py --out DIR --check gia-vang
```

`build.py` chép mọi gói thành `lab/<loại>-<tên>` (loader hiện chỉ nhận `lumix/` và `lab/`; như `packages/TESTS/run.py`),
đổi import trong bản sao cảnh, dịch bằng `lumix.compiler-runtime/v2/compiler/dom2pdp.py` ra `<cảnh>.pdp/.dpv/.json`, rồi ghép
`<cảnh>.bin` bằng `lumix.firmware-One/tools/dp/dpctl.py blob`. `--check` chạy mỗi cảnh 1000 khung (`--frames N`) hai lần trên
runtime rt2 của `packages/TESTS/host/fxplay.c` (cảnh gọi `sys/` đi đường `.lsb`, giờ giả 10:00:00 ngày 2026-12-11;
`<particles>` thay bằng `<div>` rỗng) và trên VM của card (`dpv_play` của firmware, `sys/` giả trả số native).

Nạp card: `python3 -I tools/dp/dpctl.py scene <cảnh>.pdp <cảnh>.dpv` (repo firmware).

## Lưu ý khi viết cảnh cho card

- Chữ sống (script ghi `.text`): sức chứa tính theo **byte UTF-8** của chữ ban đầu; chữ Việt dài hơn bị cắt, đặt `max="N"` (byte).
- Card chỉ đổi alpha / màu / nội dung của `<text>`; rect đổi được x/y/alpha; `<particles>` đổi được alpha. Script không ẩn
  được `<qr>` (dom2pdp bỏ qua `qr.alpha` / `qr.x`): `khai-truong` che mã bằng một rect đen.
- Canvas đục; màu của `fill()` phải là hằng lúc dịch; trong `draw()` mọi `fill` trước mọi `text`.
- `fx/*` 1.0.0 (màu trong mảng) và các gói dùng handle (`clock/*`, `typo/*`) chưa dịch được ra card; dùng `<particles>`.

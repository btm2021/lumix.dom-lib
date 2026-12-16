# lumix/i18n 0.1.0

Đổi ngôn ngữ của biển theo nhịp (Việt / English cho khu du lịch): một vòng ngôn ngữ, mỗi thứ giữ một thời gian, có mờ ra/vào. Cảnh giữ chữ của từng ngôn ngữ và hiện cái đang tới lượt.

API:
- `enum Lang { vi, en, zh, ko, ja }` (zh, ko, ja cần font có chữ đó)
- `i18n_setup(hold, fade)`, `i18n_add(l)` (tối đa 8, theo thứ tự thêm), `i18n_step(dt)` trong `update()`
- `i18n_lang()`, `i18n_is(l)`, `i18n_alpha()` (0..255), `i18n_set(l)`, `i18n_pause(p)`

Ví dụ:
```
<text bind-visible="i18n_is(Lang.vi)" bind-alpha="i18n_alpha()">GIÁ VÀNG HÔM NAY</text>
<text bind-visible="i18n_is(Lang.en)" bind-alpha="i18n_alpha()">GOLD PRICE TODAY</text>
…
function init() { i18n_setup(3s, 400ms); i18n_add(Lang.vi); i18n_add(Lang.en); }
function update(dt: time) { i18n_step(dt); }
// canvas: text(4, 8, i18n_is(Lang.vi) ? "MO CUA" : "OPEN", #ffcc00);
```

Font canvas chưa có chữ Việt (in "?"): chữ có dấu đặt ở phần tử `text` thường. Tham số: hold, fade. Chi phí: cảnh thử `i18n-swap.dom`: tb 68, tối đa 475. Trên card (`.dpv`): 1052 B, dịch được.

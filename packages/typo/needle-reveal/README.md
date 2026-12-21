# typo/needle-reveal

Chữ lộ ra từng bước sau một mũi kim: cửa sổ cắt (`clip_w`) rộng thêm `w/count` mỗi `interval` ms theo bước nhảy (không mượt), từ mép trái, rồi giữ nguyên. Hợp với đường chỉ khâu, con trỏ gõ, thước đo: chỗ nào có một hàng "mốc" chạy ngang thì chữ lộ theo đúng mốc đó.

Dùng: mỗi dòng là một phần tử `<text>` có `text-overflow: clip`, nằm trong `<div rect>`; gọi `needlereveal_add(e, w, count, start, interval)` từng dòng ở `init()` (tối đa 8), `needlereveal_setup(period)` một lần sau đó, `needlereveal_step(dt)` ở `update()`. Đồng hồ riêng, lặp mỗi `period` ms (nên chia hết 30000).

## Ví dụ

```
<div id="c0" rect="4,10,184,24"><text id="w0" class="t">SỬA GỌN</text></div>
<script>
import { needlereveal_add, needlereveal_setup, needlereveal_step } from "typo/needle-reveal";
function init() {
  needlereveal_add(#w0, 184, 14, 300, 140);
  needlereveal_setup(30s);
}
function update(dt: time) { needlereveal_step(dt); }
</script>
```

## Tham số

| Tham số | Khoảng | Ý nghĩa |
|---|---|---|
| `w` | px | bề rộng hộp chữ (cửa sổ cắt mở tới đó) |
| `count` | 1..40 | số bước |
| `start` | ms | lúc bước đầu tiên hiện, tính trong chu kỳ |
| `interval` | 20..2000 ms | thời gian mỗi bước |
| `period` | 1000..30000 ms | độ dài vòng lặp của đồng hồ riêng |

Nhẹ: chỉ ghi `clip_x`/`clip_w` khi bước đổi; không cấp phát. Cần runtime có cửa sổ cắt sống (flux 1.7.5).

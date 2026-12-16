# lumix/list 0.1.0

Danh sách dài trên màn nhỏ: chia trang (mỗi lần `rows` mục) hoặc cuộn từng dòng mượt, lặp vòng về mục đầu. Gói giữ vị trí; cảnh tự vẽ các dòng (chuỗi không truyền qua hàm được trên card).

API:
- `enum Mode { page, scroll }`; `list_setup(items, rows, row_h, mode, hold, move)`; `list_step(dt)` trong `update()`
- `list_item(r)`: mục ở dòng hiện r (scroll: dòng `rows` là dòng đang vào), -1 nếu trống; `list_y(r)`: toạ độ y của dòng r (đã trừ độ cuộn)
- `list_on(i)` (cho `bind-visible`), `list_row(i)`, `list_page()`, `list_pages()`, `list_next()`, `list_pause(p)`

Hai cách dùng:
```
// canvas đúng bằng vùng danh sách, cuộn:
for (r in 0..6) { let k = list_item(r); if (k == 0) { text(2, list_y(r), "SJC 1L 85.500", #ffcc00); } else if (k == 1) { … } }
// phần tử thường, chia trang:
<text bind-visible="list_on(3)">GIAM 10% …</text>   (mục i đặt ở hàng i % rows bằng CSS)
```

Tham số (`lumix.json`): rows, row_h, mode, hold, move. Chi phí: cảnh thử `list-scroll.dom` (8 mục, 5 dòng, canvas): tb 172, tối đa 1420; `list-pages.dom` (7 mục, 3 dòng, phần tử): tb 29, tối đa 281. Trên card (`.dpv`): 1360 B và 1128 B, dịch được.

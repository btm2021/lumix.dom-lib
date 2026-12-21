# fx/dice-bounce 0.1.0

Một xúc xắc vuông có chấm tròn lăn từ ngoài tấm vào, nảy ba lần (cao 100%, 55%, 25% độ cao đầu, thời gian mỗi lần nảy tỉ lệ căn bậc hai độ cao), mỗi lần chạm sàn đổi mặt (2, 5, 3 rồi 6 chấm), bóng dưới sàn mất dần theo độ cao. Lần chạm cuối: mục tiêu lún `dent` px trong 300 ms và một vòng 8 tia sáng loang ra 12 px. Không dùng canvas: cảnh cấp 18 hình chữ nhật rời (div không con) và gói dời chúng, nên màu, thứ tự chồng lớp và bảng màu do cảnh quyết.

## API
- `dicebounce_add(e: el)` gọi đúng 18 lần theo thứ tự: 0 thân; 1 bóng rộng; 2 bóng hẹp; 3..9 chấm (trên-trái, trên-phải, giữa-trái, tâm, giữa-phải, dưới-trái, dưới-phải); 10..17 tia sáng.
- `dicebounce_setup(x_from, x_to, floor, size, hop, roll, start, dent)`
- `dicebounce_cycle(ms)` độ dài vòng (mặc định 30000; đặt bằng tổng thời lượng các màn)
- `dicebounce_step(dt: time)` từ `update()`
- `dicebounce_dent(): int` số px mục tiêu nên lún lúc này; cảnh dời mục tiêu bằng giá trị đó.

Tham số (lumix.json, thứ tự đối số của `setup`): `x_from` mép trái lúc xuất phát, `x_to` mép trái lúc nằm yên, `floor` y của cạnh dưới xúc xắc, `size` cạnh 12..40, `hop` độ cao nảy đầu 6..40, `roll` ms của cả lần lăn, `start` ms bắt đầu trong vòng, `dent` px lún 0..8.

## Ví dụ
Xem cảnh thử `packages/TESTS/scenes/fx-dice-bounce.dom`: 18 `div` (thân, hai bóng, bảy chấm, tám tia), gọi `dicebounce_add` đúng thứ tự trong `init()`.

## Card
Khoảng 18 phần tử, dưới 70 ô giá trị, không canvas, không cấp phát. Số bước/khung đo bằng `lf fx check` (xem `cost`). Không xoay mặt xúc xắc (card không có xoay): đổi mặt thay cho xoay.

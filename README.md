# lumix.dom-lib

Kho lib giao diện DOM script của Lumix: các gói `.djs`/`.dcss` (hiệu ứng, nền, viền, chữ, đồng hồ, lib nền tảng) mà compiler gộp vào `.pdp`.
Card không biết lib, chỉ thấy `.pdp` đã nướng. Lib hệ thống `sys/…` là native trên firmware, không nằm ở đây.
Mọi gói do Lumix tự viết. Nguồn gốc: `packages/` của `lumix.css-framework` (commit 01b98ec). Chưa có kit.

## Bố cục

```
packages/<loại>/<tên>/   lumix.json, index.djs, index.dcss, README.md  (loại: lumix bg border clock typo; lab cho thử nghiệm)
packages/TESTS/          cảnh thử (scenes/*.dom) và run.py
tools/registry.py        quét lumix.json, sinh/kiểm registry.json
registry.json            chỉ mục: mỗi bản có path, tag, sha256 từng file, sha256 gộp
```

## Thêm hoặc nâng một gói

1. Sửa/thêm `packages/<loại>/<tên>/` với `lumix.json` đủ `name` (khớp thư mục), `version` (semver), `description`, `script` (gói chỉ CSS thì bỏ `script`).
2. **Bản đã phát hành không sửa**: đổi nội dung thì tăng `version`.
3. Chạy test (cần `lumix.compiler-runtime` cạnh repo, hoặc đặt `LUMIX_CR`):
   `LUMIX_CR=... python3 -I -B packages/TESTS/run.py` (exit 0): mỗi cảnh dịch bằng `dom2pdp` và chạy trên `dpv_play` (runtime dp của card trên máy), hai lần, 0 cắt ngân sách
4. `python3 -I tools/registry.py --write` rồi `python3 -I tools/registry.py --check` (self-check: `--selftest`).
5. Commit, push, rồi gắn tag `<tên>@<version>` (ví dụ `bg/stars@2.0.1`) lên commit đó.

Xoá một gói: xoá thư mục rồi `--write`; các bản đã phát hành vẫn nằm trong `registry.json` kèm `"removed": true` (store không bày, bản ghim cũ vẫn tra được). Hiệu ứng hạt (mưa, tuyết, lấp lánh, confetti, lửa) không còn là gói: dùng `<particles preset="...">` của runtime (ADR-0157).

`--check` báo lỗi khi `registry.json` lệch đĩa, khi bản có trong `registry.json` ở HEAD mà file đổi, hoặc `lumix.json` thiếu trường. README.md của gói không tính vào sha256.

## Cách compiler sẽ tải (kế hoạch, compiler chưa hiện thực)

- URL: `https://raw.githubusercontent.com/btm2021/lumix.dom-lib/<tag>/<path>/<file>` (đọc `registry.json` ở `main` để biết path, tag, file).
- Kiểm sha256 từng file với `registry.json`; ghi tên, bản, sha vào `lumix.lock`; cache cục bộ đúng bản + sha thì không tải lại.
- Tên gói sẽ đổi sang kiểu npm `@lumix/<x>` khi compiler hỗ trợ (`docs/11_sys_va_goi.md` mục 5.3 ở `lumix.DOMScript`); tên hiện tại (`bg/stars`...) giữ nguyên tới lúc đó.

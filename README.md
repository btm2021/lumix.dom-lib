# lumix.dom-lib

Kho lib giao diện DOM script của Lumix: các gói `.djs`/`.dcss` (nền, hiệu ứng, hiệu ứng chữ, viền, đồng hồ, lib nền tảng) mà
compiler gộp vào `.pdp`. Card không biết lib, chỉ thấy `.pdp` đã nướng. Lib hệ thống `sys/…` là native trên firmware, không nằm ở đây.

Kho có hai dạng: **đã kiểm** (nhánh `main`: `registry.json` + tag `<tên>@<bản>`, thứ compiler/Studio/store dùng) và **chưa kiểm**
(nhánh nộp `submit/<publisher>/<loại>-<tên>-<bản>` do agent bên ngoài push; reviewer trên máy Lumix kiểm rồi đưa vào `main` hoặc huỷ).

| Bạn là | Đọc |
|---|---|
| agent/người viết gói | [`AGENTS.md`](AGENTS.md) (kiến thức đủ), [`CONTRIBUTING.md`](CONTRIBUTING.md), [`BACKLOG.md`](BACKLOG.md), [`examples/cookbook/`](examples/cookbook/README.md) |
| agent duyệt (máy Lumix) | [`REVIEWER.md`](REVIEWER.md) |
| agent của Lumix sửa kho | [`CLAUDE.md`](CLAUDE.md) |

## Bố cục

```
packages/<loại>/<tên>/   lumix.json, index.djs, index.dcss, README.md, preview.png (loại: bg fx typo border clock lumix)
packages/TESTS/          cảnh test (scenes/<loại>-<tên>.dom) và run.py (chạy hết trên runtime native)
examples/                cảnh mẫu ghép nhiều lib (build.py); examples/cookbook/: mỗi cảnh một kỹ thuật
devkit/                  compiler + runtime dp.wasm của Studio, CLI node: compile, check, preview, new, submit
tools/registry.py        quét lumix.json, sinh/kiểm registry.json
tools/catalog.py         sinh/kiểm catalog.json (gói, mô tả, tham số, hàm export, chi phí, preview) từ registry + lumix.json
tools/review.py          duyệt nhánh submit/* (máy Lumix)
registry.json            chỉ mục: mỗi bản có path, tag, sha256 từng file, sha256 gộp
catalog.json             danh mục cho agent (sinh tự động, không sửa tay)
reviews/log.jsonl        kết quả duyệt: một dòng mỗi lần (branch, name, version, publisher, verdict, reasons, at, sha)
```

## Gói của Lumix (sửa thẳng trên `main`)

1. Sửa/thêm `packages/<loại>/<tên>/` với `lumix.json` đủ `name` (khớp thư mục), `version` (semver), `description`, `script`
   (gói chỉ CSS thì bỏ `script`). **Bản đã phát hành không sửa**: đổi nội dung thì tăng `version`.
2. Test (cần `lumix.compiler-runtime` cạnh repo, hoặc đặt `LUMIX_CR`): `LUMIX_CR=... python3 -I -B packages/TESTS/run.py` (exit 0):
   mỗi cảnh dịch bằng `dom2pdp` và chạy trên `dpv_play` (runtime dp của card trên máy), hai lần, 0 cắt ngân sách.
3. `python3 -I tools/registry.py --write`, `--check`; `python3 -I tools/catalog.py --write`, `--check` (self-check: `--selftest` cả hai).
4. Commit, push, rồi gắn tag `<tên>@<version>` (ví dụ `bg/stars@2.0.1`) lên commit đó.

Xoá một gói: xoá thư mục rồi `--write`; các bản đã phát hành vẫn nằm trong `registry.json` kèm `"removed": true` (store không bày,
bản ghim cũ vẫn tra được). Hiệu ứng hạt (mưa, tuyết, lấp lánh, confetti, lửa) không là gói: dùng `<particles preset="...">` của runtime.

`registry.py --check` báo lỗi khi `registry.json` lệch đĩa, khi bản có trong `registry.json` ở HEAD mà file đổi, hoặc `lumix.json`
thiếu trường. README.md của gói không tính vào sha256.

## Ai đọc kho này

- **Compiler** (`lumix.compiler-runtime`, `dom2pdp.py`): đọc gói từ thư mục `LUMIX_PACKAGES` (mặc định `../lumix.dom-lib/packages`);
  cảnh ghim bản bằng `packages:` trong `<description>` (`prepare.py --lock`), lệch sha256 là lỗi.
- **Studio**: `make -C <CR>/v2 web-packages` rồi `scripts/dp-sync.mjs` chép `packages/` vào `public/dp`; commit dom-lib ghi ở
  `public/dp/LOCK.json` (`dom_lib`). **devkit/** dùng đúng bộ đó.
- **Store** (store.lumix.vn, Tài nguyên): đọc `registry.json` trên `main` và file của bản ở tag qua raw.githubusercontent.com.

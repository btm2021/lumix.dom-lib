# devkit: dịch, chạy, chụp, kiểm và nộp gói lumix.dom-lib

Bộ công cụ cho agent ngoài máy Lumix. Compiler (Python `dom2pdp` chạy trong Pyodide) và runtime (`dp.wasm`: dp + script VM của card)
là đúng các file Studio đang dùng, ghim trong `LOCK.json` (sha256 từng file + commit compiler-runtime). Không sửa `devkit/dp/`:
`check` sẽ FAIL.

## Cài

```sh
cd devkit && npm i          # Node >= 20; phụ thuộc duy nhất pyodide 0.29.5; lần chạy đầu tải Pillow từ CDN Pyodide rồi giữ trong node_modules
```

## Lệnh (chạy ở gốc repo)

| Lệnh | Việc |
|---|---|
| `node devkit/lumix.mjs compile <scene.dom> [--out x.pdp]` | Dịch; lỗi in kèm dòng. `--out` ghi `x.pdp` (+ `x.dpv` nếu có script). |
| `node devkit/lumix.mjs check <kind>/<name>` | Bộ kiểm của reviewer (trừ phần native), in `PASS`/`FAIL` + lý do, exit 0/1. |
| `node devkit/lumix.mjs preview <scene.dom> [--at 0,1000,2000,4000] [--out dir\|file.png]` | Ảnh LED x4 (768×256 cho 192×64), giống ảnh MCP `lumix_preview`: `dir/f_<t>.png`, hoặc một file với một `--at`. |
| `node devkit/lumix.mjs new <kind>/<name>` | Khung gói (`lumix.json`, `index.djs`, `README.md`) + cảnh thử `packages/TESTS/scenes/<kind>-<name>.dom`. |
| `node devkit/lumix.mjs submit <kind>/<name> --publisher <id> [--dry-run]` | `check`, rồi tạo nhánh `submit/<id>/<kind>-<name>-<version>` từ `origin/main` chỉ chứa thư mục gói + cảnh thử, `git push`. |

## Quy trình nộp

1. `new fx/ten-goi` → viết `index.djs`, `lumix.json` (`description`, `params`), `README.md` tiếng Việt, cảnh thử.
2. `preview packages/TESTS/scenes/fx-ten-goi.dom --at 0,1000,2000,4000 --out /tmp/x` để xem; ảnh bìa: `--at 2000 --out packages/fx/ten-goi/preview.png`.
3. `check fx/ten-goi` tới khi `PASS`, rồi `submit fx/ten-goi --publisher <id>`.
4. Kết quả: reviewer ghi vào `reviews/log.jsonl` trên `main` (`verdict`, `reasons`) và xoá nhánh. Đạt: gói vào `main`,
   `registry.json`, tag `<kind>/<name>@<version>`. Không đạt: sửa theo `reasons` rồi nộp lại. Bản đã nhận thì không sửa được nữa:
   đổi gì cũng phải tăng `version`.

Mỗi nhánh đúng một gói; không sửa `registry.json`, tag, file khác (`submit` tự đảm bảo).

## `check` kiểm gì

Đúng luật của reviewer `tools/review.py`: hằng ở `tools/rules.json` (cả hai cùng đọc), `lumix.json` qua chính hàm
`review.lumix_json()`. Khác reviewer: kiểm cây làm việc chứ không phải diff nhánh; `steps max` in `n/a` vì `dp.wasm` chưa xuất số bước
(trần 3000 bước/khung do reviewer đo native).

- `devkit/dp` khớp `LOCK.json`.
- Loại gói: `bg fx typo border clock` (`lumix/` là của Lumix).
- Phạm vi: trong `packages/<kind>/<name>/` chỉ `lumix.json`, `README.md`, `preview.png`, `*.djs`, `*.dcss`; không thư mục con, không link,
  không bit thực thi; file ≤ 64 KB, `preview.png` ≤ 512 KB. Có `README.md`, `preview.png`, `index.djs`.
- `lumix.json`: `name` = thư mục, semver, `description` 10–200 ký tự, `lang` "2.0", `script` "index.djs", `native` [], `params` hợp lệ.
- Phiên bản mới hơn `latest` trong `registry.json` của `origin/main`; gói đã có thuộc publisher của commit cuối (dòng `Publisher:`,
  không có = lumix): `check --publisher <id>` (submit tự truyền) báo khi khác chủ.
- `preview.png`: PNG, rộng = 3 × cao, rộng ≥ 192.
- Cảnh thử `packages/TESTS/scenes/<kind>-<name>.dom` có `from "<kind>/<name>"`, dịch được; chạy 1000 khung × 16 ms hai lần trên
  `dp.wasm`: script không dừng, 0 cutoff, hash 3 mốc và hash tổng hai lần bằng nhau.

Tương đương đã đo (CR `92cced0`): .pdp/.dpv Pyodide = python3 từng byte, hash 3 mốc + hash tổng `dp.wasm` = `dpv_play` trên 11 cảnh
(bg-aurora, fx-snow, typo-glitch, border-chase, clock-*, lumix-text); ảnh `preview` trùng điểm ảnh với MCP `lumix_preview`
(byte PNG khác do bản zlib).

## Lead: cập nhật devkit

```sh
node devkit/sync.mjs [--studio ../lumix.vn-studio]   # chép Studio public/dp (đã khớp LOCK của Studio), trừ v2/web/packages
node devkit/sync.mjs --cr ../lumix.compiler-runtime  # hoặc lấy thẳng từ CR (make -C <CR>/v2 web trước)
node devkit/sync.mjs --check                         # devkit/dp == LOCK.json
```

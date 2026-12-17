# CLAUDE.md

Kho lib giao diện DOM script (xem README.md). Quy tắc cho agent:

- Bản đã phát hành không sửa: đổi nội dung một gói thì tăng `version` trong `lumix.json`. `tools/registry.py --check` bắt lỗi này.
- Test trước khi báo xong: `LUMIX_CR=/Users/baotm/Desktop/lumix.compiler-runtime python3 -I -B packages/TESTS/run.py` (exit 0; dom2pdp + dpv_play của CR), `python3 -I -B examples/build.py --check` (và `--dir examples/cookbook --check`), `python3 -I tools/registry.py --selftest`, `--write`, `--check`, `python3 -I tools/catalog.py --selftest`, `--write`, `--check`, `LUMIX_CR=... python3 -I -B tools/review.py --selftest`. Không sửa test cho qua.
- Không bí mật, token, khoá trong repo. Build/tạm ra ngoài repo (`FXTEST_BUILD`), không commit.
- Tài liệu tiếng Việt; code, tên gói, commit tiếng Anh.
- Không đổi tên gói sang `@lumix/` trước khi compiler hỗ trợ.
- Gói ngoài chỉ vào `main` qua `tools/review.py` (`REVIEWER.md`); không sửa tay `catalog.json`, `reviews/log.jsonl`. Đổi gói/tool thì cập nhật `AGENTS.md` nếu luật đổi.
- Lib hệ thống `sys/` là việc của runtime/firmware, không thêm ở đây.

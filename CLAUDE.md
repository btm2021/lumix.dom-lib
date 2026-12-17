# CLAUDE.md

Kho lib giao diện DOM script (xem README.md). Quy tắc cho agent:

- Bản đã phát hành không sửa: đổi nội dung một gói thì tăng `version` trong `lumix.json`. `tools/registry.py --check` bắt lỗi này.
- Test trước khi báo xong: `LUMIX_CR=/Users/baotm/Desktop/lumix.compiler-runtime python3 -I -B packages/TESTS/run.py` (exit 0; dom2pdp + dpv_play của CR), `python3 -I -B examples/build.py --check`, `python3 -I tools/registry.py --selftest`, `--write`, `--check`. Không sửa test cho qua.
- Không bí mật, token, khoá trong repo. Build/tạm ra ngoài repo (`FXTEST_BUILD`), không commit.
- Tài liệu tiếng Việt; code, tên gói, commit tiếng Anh.
- Không làm kit; không đổi tên gói sang `@lumix/` trước khi compiler hỗ trợ.
- Lib hệ thống `sys/` là việc của runtime/firmware, không thêm ở đây.

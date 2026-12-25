---
name: commit
description: >
  Soạn commit message chuẩn Conventional Commits cho bất kỳ repo nào (không
  phụ thuộc stack), BẮT BUỘC có mô tả rõ ràng, đầy đủ, chi tiết (cái gì thay
  đổi, tại sao, ảnh hưởng) — không chấp nhận message 1 dòng mơ hồ kiểu
  "update"/"fix bug"/"wip". Đọc diff đã staged, suy ra loại thay đổi
  (feat/fix/docs/refactor/test/chore/perf/build/ci), phạm vi (scope), và lý
  do (why) — rồi trình người dùng duyệt, chỉ tạo commit sau khi được xác
  nhận rõ ràng. Dùng khi người dùng gõ /dev-common:commit.
argument-hint: "[trống = diff đã staged | 'all' = cả unstaged | gợi ý lý do thay đổi]"
disable-model-invocation: true
allowed-tools: Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git show:*), Bash(git commit:*), Bash(git add:*)
---

# Soạn commit message (dev-common)

Phạm vi/ngữ cảnh người dùng cung cấp (có thể trống): $ARGUMENTS

Nguyên tắc cố định: **mọi commit đều phải có mô tả rõ ràng, đầy đủ, chi
tiết** — không chấp nhận message 1 dòng mơ hồ kiểu "update", "fix bug",
"wip".

## Bước 1 — Lấy diff

- Trống → `git diff --staged`. Nếu rỗng, báo "chưa có gì staged" và dừng,
  không tự `git add`.
- `all` → `git diff HEAD` (cả staged + unstaged); nếu người dùng xác nhận
  muốn commit cả phần unstaged, mới `git add` đúng các file đó.

## Bước 2 — Suy luận nội dung commit

- Đọc `git log -10 --oneline` để bắt đúng văn phong/convention repo đang
  dùng (có dùng Conventional Commits không, có prefix ticket không, ngôn
  ngữ Việt hay Anh). Không có convention rõ → dùng Conventional Commits.
- Xác định `type`: `feat` (thêm tính năng), `fix` (sửa lỗi), `docs`,
  `refactor` (đổi cấu trúc không đổi hành vi), `test`, `chore`, `perf`,
  `build`, `ci`. Chọn đúng một loại chính; nếu diff pha trộn nhiều loại
  không liên quan, đề xuất tách commit thay vì gộp.
- Xác định `scope` ngắn gọn (tên module/thư mục chính bị ảnh hưởng).
- **Kiểm tra vệ sinh diff**: có secret/credential/file build lẫn vào không
  — cảnh báo ngay, không commit tới khi người dùng quyết định.

## Bước 3 — Soạn message, LUÔN gồm đủ các phần sau, không rút gọn

- **Subject**: `<type>(<scope>): <mô tả ngắn, mệnh lệnh cách, không chấm
  cuối câu>`.
- **Body — "Cái gì"**: mô tả cụ thể phần code/file nào thay đổi, theo cách
  nào (không lặp lại diff, nhưng đủ chi tiết để người đọc không cần mở diff
  mới hiểu).
- **Body — "Tại sao"** (why): lý do/ngữ cảnh thực sự (từ hội thoại, `$ARGUMENTS`,
  hoặc commit trước) — không bịa nếu không có thông tin, khi đó hỏi người
  dùng lý do trước khi soạn tiếp.
- **Ảnh hưởng** (nếu có): breaking change, tác động tới module/API khác,
  việc cần làm tiếp theo. Ghi `BREAKING CHANGE: ...` trong footer nếu đúng
  là breaking change.
- Thay đổi thực sự quá nhỏ/hiển nhiên (vd sửa 1 typo) để có "tại sao" đáng
  kể → vẫn nêu rõ phạm vi cụ thể thay vì bỏ trống, không vì vậy mà quay lại
  dùng message 1 dòng.

## Bước 4 — Trình người dùng duyệt

Hiển thị message đầy đủ, hỏi: commit luôn, sửa lại, hay hủy.

## Bước 5 — Chỉ commit sau khi được xác nhận rõ ràng

```bash
git commit -F - <<'EOF'
<message>
EOF
```

Sau đó `git log --oneline -1` để xác nhận.

## Quy tắc an toàn

- Luôn tạo commit mới: không `--amend`, không `--no-verify`, không bỏ qua
  signing. Hook fail → tìm nguyên nhân, không lách hook.
- Không `git push`, không `git reset --hard`, không tự đổi branch.
- Đang ở branch mặc định (main/master) → nhắc người dùng một câu trước khi
  commit, nhưng vẫn theo quyết định của họ.
- Không tự tạo branch mới, không tự thực hiện các hành động trên nếu người
  dùng chưa yêu cầu hoặc chưa đồng ý rõ ràng — luôn hỏi xác nhận trước.

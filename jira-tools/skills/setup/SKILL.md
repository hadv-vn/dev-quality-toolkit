---
name: setup
description: >
  Hướng dẫn thiết lập plugin jira-tools khi team đã chốt dùng tracker nào
  (Jira, Linear, GitHub Issues...). Plugin này hiện là KHUNG RỖNG — chưa có
  MCP server thật nào được cấu hình vì chưa biết team dùng tracker gì và
  chưa có credential. Dùng khi người dùng gõ /jira-tools:setup.
disable-model-invocation: true
---

# Thiết lập jira-tools

Plugin này chưa có agent/MCP server hoạt động. Để hoàn thiện, cần:

## Bước 1 — Chốt tracker

Hỏi người dùng: team đang dùng Jira (Cloud/Server), Linear, hay GitHub
Issues? Mỗi loại cần MCP server khác nhau:
- **Jira**: MCP server Atlassian chính thức (hoặc community), cần
  `JIRA_BASE_URL`, `JIRA_EMAIL`, `JIRA_API_TOKEN` (hoặc OAuth).
- **Linear**: MCP server Linear chính thức, cần `LINEAR_API_KEY`.
- **GitHub Issues**: có thể dùng `gh` CLI qua `Bash` thay vì MCP riêng, vì
  `gh` đã đủ mạnh cho issue/PR.

## Bước 2 — Khai báo MCP server trong plugin

Tạo file `.mcp.json` ở thư mục gốc plugin (`jira-tools/.mcp.json`), ví dụ
cho Jira:

```json
{
  "mcpServers": {
    "jira": {
      "command": "npx",
      "args": ["-y", "@tên-package-mcp-jira"],
      "env": {
        "JIRA_BASE_URL": "${JIRA_BASE_URL}",
        "JIRA_EMAIL": "${JIRA_EMAIL}",
        "JIRA_API_TOKEN": "${JIRA_API_TOKEN}"
      }
    }
  }
}
```

KHÔNG commit giá trị credential thật vào file này — dùng biến môi trường
(`${VAR}`) để người dùng tự cấu hình máy/CI của họ qua `claude mcp`/biến
môi trường hệ thống, không hardcode token vào git.

## Bước 3 — Thêm skill/agent sử dụng MCP server

Sau khi MCP server chạy được (kiểm tra qua `/mcp` trong phiên Claude Code),
viết thêm skill (vd: `/jira-tools:sync-task` để đồng bộ task-classifier của
plugin `dev-common` lên tracker thật) và cập nhật `plugin.json` để khai báo
`mcpServers` trỏ tới `.mcp.json` này.

## Bước 4 — Cập nhật plugin.json

Bỏ dòng `[KHUNG RỖNG ...]` trong `description`, bump version lên `0.1.0`,
và thêm field `"mcpServers": "./.mcp.json"` khi đã có server hoạt động thật.

Nếu người dùng chưa chốt được tracker, dừng ở Bước 1 — không tự chọn một
tracker để cấu hình thay.

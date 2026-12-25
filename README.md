# dev-quality-toolkit — Hướng dẫn sử dụng plugin

Marketplace Claude Code nội bộ, gồm các plugin agent/skill phục vụ senior
developer, thiết kế game, và một số việc cá nhân khác. Tài liệu này tóm tắt
từng plugin và cho ví dụ cách gọi **mỗi** skill/agent.

## Cách bật plugin

```bash
# Thêm marketplace (một lần)
claude plugin marketplace add <đường-dẫn-repo-này>

# Cài một plugin cụ thể
claude plugin install <tên-plugin>@dev-quality-toolkit
```

Hoặc chạy `./manage-plugin.sh` (bash) / `./manage-plugin.ps1` (PowerShell) để
chọn cài/gỡ qua menu tương tác.

**Hai kiểu gọi khác nhau:**
- **Skill (command)** — gọi tường minh bằng `/tên-plugin:tên-skill [tham số]`.
- **Agent (subagent)** — không gõ slash; chỉ mô tả việc cần làm bằng ngôn ngữ
  tự nhiên, Claude Code tự chọn đúng agent theo mô tả đã đăng ký (có thể nêu
  thẳng tên agent nếu muốn ép dùng đúng agent đó).

## Tổng quan plugin

| Plugin | Nội dung | Bật ở đâu |
|---|---|---|
| [`dev-common`](#dev-common) | Quy ước commit, tư vấn chọn agent, review tổng quát, bảo mật baseline, ghi log, phân loại việc, doc/quy trình xuyên suốt (ADR, changelog, RTM, onboarding, PR description...) | Mọi repo |
| [`software-workflow`](#software-workflow) | Toàn bộ SDLC phần mềm: API, migration, test, deploy, review theo stack (Android/Qt/Python), security/performance/architecture/dependency sâu, design (SRS/HLD/LLD/...), devops (CI/IaC/Docker/release/incident) | Repo phần mềm |
| [`game-workflow`](#game-workflow) | Quy trình game: build pipeline, asset, hiệu năng, playtest | Repo game |
| [`jira-tools`](#jira-tools) | *(khung rỗng)* MCP server + skill nối tracker (Jira/Linear/GitHub Issues) | Team dùng chung một tracker |
| [`game-unity`](#game-unity) | Chi tiết riêng Unity | Repo game dùng Unity |
| [`game-unreal`](#game-unreal) | Chi tiết riêng Unreal Engine | Repo game dùng Unreal |
| [`game-godot`](#game-godot) | Chi tiết riêng Godot | Repo game dùng Godot |
| [`android-toolkit`](#android-toolkit) | Viết mock test cho Android | Repo Android |
| [`agent-architect`](#agent-architect) | Thiết kế/tạo mới sub-agent chuẩn production | Repo đang xây agent/plugin |
| [`ai-transformation`](#ai-transformation) | Đối chiếu project với chuẩn nội bộ AI Transformation v3.0 + tính KPI | Project áp dụng chuẩn này |
| [`game-design-toolkit`](#game-design-toolkit) | Thiết kế game tu tiên/xianxia: GDD, combat, kinh tế, cốt truyện | Repo/tài liệu thiết kế game xianxia |
| [`teacher`](#teacher) | Soạn giáo án/slide/đề kiểm tra môn GDCD | Máy cá nhân soạn giáo án (không phải repo code) |

---

## dev-common

| Tên | Loại | Dùng khi | Ví dụ gọi |
|---|---|---|---|
| `commit` | skill | Soạn commit message chuẩn Conventional Commits, BẮT BUỘC mô tả đầy đủ (cái gì/tại sao/ảnh hưởng) | `/dev-common:commit` (diff đã staged) hoặc `/dev-common:commit all` |
| `init` | skill | Khởi tạo/cập nhật file rule phong cách code (CLAUDE.md) cho project theo 9 triết lý lập trình huyền thoại | `/dev-common:init` hoặc `/dev-common:init docs/CODE_STYLE.md` |
| `init-project` | agent | Agent đứng sau skill `init`, khảo sát project + viết phần "Áp dụng vào project này" cho từng nguyên tắc | Thường được `init` tự gọi; có thể gọi thẳng: "Khởi tạo file rule phong cách code cho project này" |
| `style-rules` | skill (nền, không gọi) | Nội dung chuẩn 9 triết lý lập trình huyền thoại (Linus, Carmack, Kent Beck...), nguồn duy nhất cho skill `init` | Không cần gọi — tự nạp khi plugin bật, `init` tự dùng |
| `code-reviewer` | agent | Review diff/PR tổng quát, không phụ thuộc ngôn ngữ | "Review diff này giúp tôi" trên repo Go/Rust chưa có reviewer riêng |
| `security-baseline-auditor` | agent | Rà soát bảo mật baseline (secret leak, injection, config lỏng lẻo) | "Audit bảo mật baseline cho repo Node.js này" |
| `logging-advisor` | agent | Rà soát/tư vấn quy ước ghi log | "Review log trong module thanh toán này có ổn không" |
| `task-classifier` | agent | Phân loại issue theo loại/ưu tiên/kích cỡ | "Phân loại giúp issue này: app crash khi mở màn hình cài đặt" |
| `agent-advisor` | skill | Tư vấn nên dùng agent nào trong toàn marketplace cho một việc cụ thể | `/dev-common:agent-advisor "cần review migration DB trước khi merge"` |
| `docs-reviewer` | agent | Review tài liệu Markdown | "Review file README.md này" |
| `doc-writer` | agent | Viết/cập nhật tài liệu kỹ thuật (README, hướng dẫn cài đặt, CONTRIBUTING) | "Viết README cho project này dựa trên code hiện có" |
| `adr-writer` | agent | Ghi lại quyết định kỹ thuật/kiến trúc thành ADR | "Ghi ADR cho quyết định chuyển từ REST sang GraphQL" |
| `changelog-writer` | agent | Tổng hợp CHANGELOG từ lịch sử commit/PR giữa hai mốc | "Tạo CHANGELOG từ tag v2.2.0 tới HEAD" |
| `qms-compliance-checker` | agent | Đối chiếu checklist chất lượng kiểu CMMI/TMMi theo giai đoạn SDLC | "Đối chiếu project này với checklist CMMI, giai đoạn nào còn thiếu" |
| `rtm-manager` | agent | Tạo/duy trì Requirements Traceability Matrix | "Tạo RTM nối yêu cầu với code/test cho tính năng giỏ hàng" |
| `progress-tracker` | agent | Theo dõi tiến độ WBS/sprint backlog, lưu trạng thái persistent | "Cập nhật tiến độ WBS hiện tại, đánh dấu task nào đã xong" |
| `root-cause-analyzer` | agent | Truy nguyên nguyên nhân gốc của sự cố/stack trace | "Đây là stack trace lỗi crash, tìm nguyên nhân gốc giúp tôi" |
| `log-analyzer` | agent | Phân tích log production diện rộng tìm pattern bất thường | "Đây là log production 1 giờ qua, tìm pattern bất thường giúp" |
| `tech-debt-tracker` | agent | Quét TODO/FIXME, dead code, API deprecated thành backlog | "Quét nợ kỹ thuật trong repo này, ưu tiên hóa giúp tôi" |
| `pr-description-writer` | agent | Viết mô tả PR từ diff theo template dự án | "Viết mô tả PR cho diff này" |
| `onboarding-guide` | agent | Giải thích codebase cho developer mới | "Giải thích kiến trúc tổng thể repo này cho người mới" |

## software-workflow

### Skill (gọi bằng `/software-workflow:<tên>`)

| Tên | Dùng khi | Ví dụ gọi |
|---|---|---|
| `pre-merge` | Kiểm tra toàn diện một thay đổi trước khi merge (điều phối reviewer theo stack) | `/software-workflow:pre-merge` hoặc `/software-workflow:pre-merge main` |
| `health-dashboard` | Quét toàn project (bảo mật, dependency, coverage, nợ kỹ thuật, kiến trúc) ra dashboard HTML | `/software-workflow:health-dashboard` hoặc `/software-workflow:health-dashboard docs/health.html` |
| `discovery-planning` | Điều phối giai đoạn Discovery & Planning (khám phá ý tưởng, PoC, ước lượng) | `/software-workflow:discovery-planning "ý tưởng thêm tính năng chat realtime"` |
| `requirements-analysis` | Điều phối giai đoạn Requirements Analysis (SRS, user story) | `/software-workflow:requirements-analysis "tính năng giỏ hàng"` |
| `architecture-design` | Điều phối giai đoạn Architecture & Design (HLD/LLD/API/data/UI) | `/software-workflow:architecture-design "thiết kế kiến trúc + API cho module thanh toán"` |
| `implementation` | Điều phối giai đoạn Implementation (refactor, upgrade dependency, nợ kỹ thuật) | `/software-workflow:implementation` (mặc định: thay đổi chưa commit) |
| `verification-testing` | Điều phối giai đoạn Verification & Testing (viết test, coverage, E2E, flaky) | `/software-workflow:verification-testing "module giỏ hàng"` |
| `release-deployment` | Điều phối giai đoạn Release & Deployment (release plan, CI fix, IaC, Docker) | `/software-workflow:release-deployment v2.3.0` |
| `operation-maintenance` | Điều phối giai đoạn Operation & Maintenance (incident, log, root cause) | `/software-workflow:operation-maintenance "API 500 tăng đột biến từ 10h sáng"` |

### Agent (mô tả việc bằng ngôn ngữ tự nhiên)

| Tên | Dùng khi | Ví dụ gọi |
|---|---|---|
| `api-contract-reviewer` | Phát hiện breaking change khi sửa API | "Tôi vừa đổi response của GET /users/:id, kiểm tra giúp có breaking change không" |
| `migration-safety-reviewer` | Đánh giá an toàn vận hành của migration DB | "Migration này thêm cột NOT NULL vào bảng 10 triệu dòng, có an toàn không?" |
| `test-gate-checker` | Cổng kiểm tra test trước khi merge/deploy | "Service thanh toán sắp deploy, kiểm tra cổng test giúp tôi" |
| `deploy-readiness-checker` | Checklist sẵn sàng deploy (config, health check, rollback) | "Service này sắp deploy lên production, checklist sẵn sàng deploy giúp tôi" |
| `android-commit-reviewer` | Review commit/diff Android (Kotlin/Java) | "Review commit này, repo Android, có vấn đề gì không" |
| `qt-cpp-commit-reviewer` | Review commit/diff Qt C++/C | "Review diff Qt C++ này trước khi merge" |
| `python-pep8-security-reviewer` | Review code Python theo PEP8 + bảo mật | "Review file `payment.py` theo PEP8 và bảo mật" |
| `security-auditor` | Audit lỗ hổng bảo mật đa ngôn ngữ (sâu hơn `dev-common:security-baseline-auditor`) | "Audit bảo mật sâu cho module auth này" |
| `performance-profiler` | Phân tích bottleneck, query chậm, N+1, memory leak | "App chậm khi load trang danh sách đơn hàng, tìm bottleneck giúp" |
| `architecture-reviewer` | Đánh giá coupling/cohesion, SOLID, circular dependency, god object | "Đánh giá kiến trúc module order-service này" |
| `dependency-auditor` | Audit dependency/package bên thứ 3 (CVE, license, lỗi thời) | "Audit toàn bộ dependency trong `package.json` này" |
| `test-writer` | Viết unit test đa ngôn ngữ/đa framework cho code hiện có | "Viết unit test cho class `OrderService` bằng Jest" |
| `test-coverage-analyzer` | Phân tích coverage, xếp ưu tiên viết test theo rủi ro | "Module thanh toán coverage đang thấp, phân tích giúp vùng nào cần test trước" |
| `e2e-test-runner` | Viết và chạy test E2E/integration (Playwright, Espresso...) | "Viết và chạy E2E test cho luồng đăng nhập bằng Playwright" |
| `flaky-test-detector` | Phát hiện/sửa flaky test dựa trên bằng chứng (chạy lại nhiều lần) | "Test `LoginTest` thỉnh thoảng fail, kiểm tra giúp có flaky không" |
| `api-doc-generator` | Sinh/cập nhật tài liệu API từ code (OpenAPI, docstring/JSDoc) | "Sinh OpenAPI spec cho các endpoint trong `routes/`" |
| `srs-writer` | Cấu trúc hóa yêu cầu thành SRS (IEEE 830 rút gọn) | "Viết SRS cho tính năng giỏ hàng từ yêu cầu đã thống nhất" |
| `wbs-writer` | Cấu trúc hóa WBS phân cấp Phase/Deliverable/Task | "Tạo WBS từ bản ước lượng effort đã có" |
| `design-doc-reviewer` | Review nội dung chuyên môn của SRS/WBS/HLD/LLD đã viết | "Review file SRS này có đủ cấu trúc IEEE 830 không" |
| `refactor-assistant` | Refactor an toàn behavior-preserving, có test trước/sau | "Refactor class `OrderService` cho dễ test hơn, không đổi hành vi" |
| `dependency-upgrader` | Nâng cấp version dependency/framework, xử lý breaking change | "Nâng cấp React 17 lên 18 cho project này" |
| `ci-fixer` | Chẩn đoán và sửa pipeline CI bị fail (không làm pass giả) | "Pipeline CI đang fail ở bước build, chẩn đoán giúp" |
| `deployment-validator` | Kiểm tra cấu hình pre-flight trước deploy | "Kiểm tra pre-flight trước khi deploy service này lên production" |
| `iac-reviewer` | Review Terraform/K8s/CloudFormation/Helm tìm cấu hình rủi ro | "Review file Terraform này có IAM quá rộng không" |
| `docker-optimizer` | Tối ưu Dockerfile (size, layer caching, bảo mật) | "Tối ưu Dockerfile này cho nhỏ gọn và an toàn hơn" |
| `requirements-analyst` | Làm rõ yêu cầu nghiệp vụ mơ hồ thành user story + acceptance criteria | "Yêu cầu này còn mơ hồ: 'cho phép user export dữ liệu' — làm rõ giúp" |
| `system-architect` | Lên kế hoạch triển khai tính năng lớn kèm trade-off | "Lên kế hoạch kiến trúc cho tính năng chat realtime, so sánh các phương án" |
| `high-level-designer` | Tài liệu hóa phương án kiến trúc đã chốt thành HLD | "Viết HLD cho module thanh toán đã chốt phương án" |
| `low-level-designer` | Chi tiết hóa HLD thành LLD (class, sequence diagram, pseudocode) | "Viết LLD cho module thanh toán từ HLD đã có" |
| `api-designer` | Thiết kế endpoint REST/GraphQL mới nhất quán convention hiện có | "Thiết kế endpoint REST cho tính năng giỏ hàng" |
| `db-schema-reviewer` | Review thiết kế schema (index, chuẩn hóa, constraint) | "Review schema bảng `orders` mới thêm này" |
| `threat-modeler` | Phân tích rủi ro bảo mật theo STRIDE trước khi có code | "Phân tích STRIDE cho luồng đăng nhập OAuth sắp xây" |
| `project-estimator` | Ước lượng effort (person-day, best/likely/worst) | "Ước lượng effort cho tính năng giỏ hàng đã được làm rõ" |
| `estimate-reviewer` | Review độ hợp lý của ước lượng effort đã có sẵn | "Review bản ước lượng effort này có hợp lý so với độ phức tạp code không" |
| `poc-evaluator` | Đánh giá kết quả PoC/spike, viết PoC Report kèm go/no-go | "Đánh giá kết quả PoC thử nghiệm message queue này" |
| `data-modeler` | Thiết kế mới mô hình dữ liệu/ERD trước khi viết migration | "Thiết kế ERD cho module giỏ hàng" |
| `ui-ux-designer` | Đặc tả wireframe/luồng màn hình trước khi code UI | "Đặc tả wireframe cho màn hình checkout" |
| `test-plan-writer` | Soạn Test Plan trước khi viết test case thật | "Soạn Test Plan cho tính năng giỏ hàng" |
| `release-manager` | Checklist điều phối một lần release (go/no-go, rollback) | "Lập kế hoạch release v2.3.0, kèm checklist go/no-go" |
| `incident-commander` | Điều phối phản ứng khi sự cố production đang diễn ra | "Production đang lỗi 500 hàng loạt, điều phối phản ứng giúp tôi" |
| `health-dashboard-generator` | Render HTML dashboard tĩnh từ kết quả các agent audit (dùng trong skill `health-dashboard`) | Không gọi trực tiếp — được `health-dashboard` tự gọi |

## game-workflow

| Tên | Loại | Dùng khi | Ví dụ gọi |
|---|---|---|---|
| `build-pipeline-reviewer` | agent | Review cấu hình build/CI của game | "Review cấu hình CI build Android + iOS cho game này" |
| `asset-pipeline-reviewer` | agent | Naming/kích thước/trùng lặp asset | "Review asset mới thêm trong PR này, có vượt budget không" |
| `game-performance-profiler` | agent | Soát code tĩnh nghi gây giật lag | "Game bị giật khi vào màn chiến đấu đông quái, soát code giúp tôi" |
| `playtest-feedback-analyzer` | agent | Tổng hợp feedback playtest thành action item | "Đây là ghi chú từ buổi playtest hôm qua, tổng hợp giúp tôi thành action item" |

## jira-tools

| Tên | Loại | Dùng khi | Ví dụ gọi |
|---|---|---|---|
| `setup` | skill | Hướng dẫn cấu hình khi team đã chốt tracker (plugin hiện là khung rỗng) | `/jira-tools:setup` |

## game-unity

| Tên | Loại | Dùng khi | Ví dụ gọi |
|---|---|---|---|
| `unity-specialist` | agent | Review pitfall đặc thù Unity (MonoBehaviour, ScriptableObject, Addressables, URP/HDRP, IL2CPP) | "Review script PlayerController.cs này" |

## game-unreal

| Tên | Loại | Dùng khi | Ví dụ gọi |
|---|---|---|---|
| `unreal-specialist` | agent | Review pitfall đặc thù Unreal (UObject GC/UPROPERTY, replication/RPC, GAS, packaging) | "RPC này có đúng chuẩn replication không" |

## game-godot

| Tên | Loại | Dùng khi | Ví dụ gọi |
|---|---|---|---|
| `godot-specialist` | agent | Review pitfall đặc thù Godot (resource dùng chung, signal, vòng đời node) | "Scene này có leak signal connection không" |

## android-toolkit

| Tên | Loại | Dùng khi | Ví dụ gọi |
|---|---|---|---|
| `android-mock-test-writer` | agent | Viết unit test JVM (Mockito-Kotlin/MockK) hoặc instrumented test (Espresso/Compose) có mock | "Viết unit test mock cho UserViewModel, cần mock UserRepository bằng MockK và test luồng lỗi network" |

## agent-architect

| Tên | Loại | Dùng khi | Ví dụ gọi |
|---|---|---|---|
| `ai-agent-architect` | agent | Thiết kế, tạo mới, hoặc nâng cấp một sub-agent đạt chuẩn production | "Tạo agent review code Python theo PEP8 và OWASP" |

## ai-transformation

| Tên | Loại | Dùng khi | Ví dụ gọi |
|---|---|---|---|
| `audit` | skill | Đối chiếu project với chuẩn nội bộ AI Transformation v3.0 (11 bước, Delegation Map, 3 luật cứng, RTM...) | `/ai-transformation:audit` hoặc `/ai-transformation:audit ./path-to-project` |
| `kpi` | skill | Tính KPI vận hành + Knowledge Health từ telemetry thật | `/ai-transformation:kpi` hoặc `/ai-transformation:kpi . ./telemetry.json` |
| `standard-auditor` | agent | Agent đứng sau skill `audit`, đọc artefact thật để chấm theo chuẩn | Thường được `audit` tự gọi |
| `kpi-analyst` | agent | Agent đứng sau skill `kpi`, tính KPI từ telemetry/code thật | Thường được `kpi` tự gọi |

## game-design-toolkit

| Tên | Loại | Dùng khi | Ví dụ gọi |
|---|---|---|---|
| `cultivation-progression-designer` | agent | Thiết kế GDD/vòng lặp gameplay + hệ thống cảnh giới tu tiên | "Thiết kế hệ thống cảnh giới tu luyện cho game xianxia này" |
| `combat-designer` | agent | Thiết kế combat/ngũ hành/AI boss-PvP, mô phỏng TTK | "Thiết kế cơ chế combat ngũ hành tương sinh tương khắc, kèm mô phỏng TTK" |
| `game-economy-designer` | agent | Thiết kế kinh tế game (source/sink, gacha+pity, IAP/VIP), chống dark pattern/P2W | "Thiết kế hệ thống gacha có pity, đảm bảo minh bạch tỉ lệ" |
| `xianxia-narrative-writer` | agent | Thế giới quan/cốt truyện/đặt tên theo văn hóa Đạo giáo-Phật giáo-thần thoại Trung Quốc | "Viết cốt truyện mở đầu và đặt tên môn phái cho game xianxia này" |

## teacher

| Tên | Loại | Dùng khi | Ví dụ gọi |
|---|---|---|---|
| `gdcd-expert` | agent | Soạn bài giảng, giáo án, đề kiểm tra, ma trận môn GDCD/GDKTPL | "Soạn giáo án bài 'Quyền và nghĩa vụ công dân' lớp 8" |
| `slide-design` | skill | Thiết kế slide PowerPoint bài giảng theo cấu trúc 7 phần (Công văn 5512) | `/teacher:slide-design "Quyền trẻ em" ./tai-lieu-tham-khao` |

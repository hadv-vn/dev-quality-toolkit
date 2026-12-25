$ErrorActionPreference = "Stop"
$repoPath = $PSScriptRoot

$allPlugins = @(
    @{ Name = "agent-architect"; Description = "Thiet ke va tao moi cac AI sub-agent chuyen nghiep" }
    @{ Name = "teacher"; Description = "Agent giao vien GDCD / Giao duc kinh te va phap luat" }
    @{ Name = "android-toolkit"; Description = "Agent viet mock test cho Android (unit test JVM Mockito-Kotlin/MockK/Robolectric, instrumented test Espresso/Compose Test)" }
    @{ Name = "ai-transformation"; Description = "Doi chieu project voi tieu chuan noi bo AI Transformation v3.0 (L0-L5, Leash A/A+, Decision Log, RTM, telemetry, Viva mini)" }
    @{ Name = "game-design-toolkit"; Description = "Agent thiet ke game tu tien/xianxia: GDD/canh gioi, combat/ngu hanh/TTK, kinh te game (chong dark pattern/P2W), the gioi quan/cot truyen" }
    @{ Name = "dev-common"; Description = "Quy uoc nen tang moi repo: commit, init file rule phong cach (9 triet ly), agent-advisor, review tong quat, bao mat baseline, log, phan loai viec, doc/quy trinh xuyen suot" }
    @{ Name = "software-workflow"; Description = "Toan bo SDLC phan mem: API/migration/test/deploy, review theo stack, security/design/devops sau (ke thua tu developer)" }
    @{ Name = "game-workflow"; Description = "Quy trinh game (khong phu thuoc engine): build pipeline, asset pipeline, hieu nang, playtest feedback" }
    @{ Name = "jira-tools"; Description = "[KHUNG RONG] MCP server + skill noi tracker (Jira/Linear/GitHub Issues) - chua cau hinh that" }
    @{ Name = "game-unity"; Description = "Chi tiet rieng Unity: MonoBehaviour, ScriptableObject, prefab, Addressables, URP/HDRP, IL2CPP" }
    @{ Name = "game-unreal"; Description = "Chi tiet rieng Unreal: UObject GC/UPROPERTY, Actor/Component, replication/RPC, GAS, packaging" }
    @{ Name = "game-godot"; Description = "Chi tiet rieng Godot: resource dung chung, signal, vong doi node, _process vs _physics_process" }
)

Write-Host ""
Write-Host "=== Ban muon lam gi? ==="
Write-Host "  [1] Install (cai dat plugin)"
Write-Host "  [2] Uninstall (go cai dat plugin)"
Write-Host ""
$action = Read-Host "Chon 1 hoac 2"

switch ($action) {
    "2" { $mode = "uninstall" }
    default { $mode = "install" }
}

Write-Host ""
if ($mode -eq "install") {
    Write-Host "=== Danh sach plugin co the cai dat ==="
}
else {
    Write-Host "=== Danh sach plugin co the go cai dat ==="
}
for ($i = 0; $i -lt $allPlugins.Count; $i++) {
    $p = $allPlugins[$i]
    Write-Host ("  [{0}] {1} - {2}" -f ($i + 1), $p.Name, $p.Description)
}
Write-Host "  [0] Tat ca"
Write-Host ""

$verbVi = if ($mode -eq "install") { "cai" } else { "go" }
$answer = Read-Host "Go so thu tu (vd: 1 3) hoac ten plugin (vd: developer teacher), hoac 0 de $verbVi tat ca"

$tokens = $answer -split '[\s,]+' | Where-Object { $_ -ne "" }

if ($tokens.Count -eq 0 -or $tokens -contains "0") {
    $selected = $allPlugins | ForEach-Object { $_.Name }
}
else {
    $selected = @()
    foreach ($t in $tokens) {
        if ($t -match '^\d+$') {
            $idx = [int]$t - 1
            if ($idx -ge 0 -and $idx -lt $allPlugins.Count) {
                $selected += $allPlugins[$idx].Name
            }
            else {
                Write-Warning "So thu tu khong hop le: $t (bo qua)"
            }
        }
        else {
            $match = $allPlugins | Where-Object { $_.Name -eq $t }
            if ($match) {
                $selected += $t
            }
            else {
                Write-Warning "Khong tim thay plugin: $t (bo qua)"
            }
        }
    }
}

$selected = $selected | Select-Object -Unique

if (-not $selected -or $selected.Count -eq 0) {
    Write-Host "Khong co plugin nao duoc chon. Da huy."
    exit 0
}

if ($mode -eq "uninstall") {
    $confirm = Read-Host "Xac nhan go cai dat: $($selected -join ', ') ? (y/N)"
    if ($confirm -notmatch '^(y|Y)$') {
        Write-Host "Da huy."
        exit 0
    }

    foreach ($plugin in $selected) {
        Write-Host "Uninstalling plugin: $plugin"
        claude plugin uninstall "$plugin@dev-quality-toolkit"
    }
}
else {
    Write-Host ""
    Write-Host "Adding marketplace: dev-quality-toolkit ($repoPath)"
    claude plugin marketplace add $repoPath

    foreach ($plugin in $selected) {
        Write-Host "Installing plugin: $plugin"
        claude plugin install "$plugin@dev-quality-toolkit"
    }
}

Write-Host ""
Write-Host "Done. Run 'claude plugin list' to verify."

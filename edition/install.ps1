# 双猫轮班版 · 一键配置脚本（不需要管理员权限）
#
# 干三件事：
#   1. 把「捏捏」「面面」两只猫的配置合并进 KuroCat 的自定义猫列表（不会覆盖你已有的猫）
#   2. 把当前显示的猫设成捏捏，并打开 2D 渲染（交接动画只在 2D 下播放）
#   3. 检查 KuroCat 是否已安装，没有就给出下载指引
#
# 用法：右键本文件 →「使用 PowerShell 运行」，或在 cmd 里执行 install.bat

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition

function Write-Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "    OK  $msg" -ForegroundColor Green }
function Write-Warn2($msg){ Write-Host "    !!  $msg" -ForegroundColor Yellow }

Write-Host @'
  ┌──────────────────────────────────────────────┐
  │   双猫轮班 KuroCat · 配置向导                │
  │   捏捏 & 面面 换班版                          │
  └──────────────────────────────────────────────┘
'@ -ForegroundColor Magenta

# ---------- 1. 找 KuroCat ----------
Write-Step '查找 KuroCat 安装位置'
$candidates = New-Object System.Collections.ArrayList

# 1) 正在运行的进程：最准（用户可能装在任意盘）
Get-Process KuroCat -ErrorAction SilentlyContinue | ForEach-Object {
  try { if ($_.Path) { [void]$candidates.Add($_.Path) } } catch { }
}

# 2) 卸载注册表项：覆盖自定义安装目录（例如装在 F:\KuroCat）
foreach ($hive in @(
  'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
  'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
  'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
)) {
  Get-ItemProperty $hive -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -like '*KuroCat*' } |
    ForEach-Object {
      foreach ($raw in @($_.DisplayIcon, $_.InstallLocation)) {
        if (-not $raw) { continue }
        $clean = ([string]$raw).Trim().Trim('"').Trim()
        if (-not $clean) { continue }
        if ($clean -match '(?i)\.exe$') { [void]$candidates.Add($clean) }
        else { [void]$candidates.Add((Join-Path $clean 'KuroCat.exe')) }
      }
    }
}

# 3) 常见默认安装位置兜底
foreach ($p in @(
  (Join-Path $env:LOCALAPPDATA 'KuroCat\KuroCat.exe'),
  (Join-Path $env:LOCALAPPDATA 'Programs\KuroCat\KuroCat.exe'),
  (Join-Path $env:ProgramFiles 'KuroCat\KuroCat.exe')
)) { if ($p) { [void]$candidates.Add($p) } }

$found = @($candidates | Where-Object { $_ -and (Test-Path $_) } | Select-Object -Unique)

if ($found.Count -eq 0) {
  Write-Warn2 '没找到已安装的 KuroCat。'
  Write-Host @'

  请先安装本仓库 Releases 里的安装包（文件名以 -setup.exe 结尾），装完再运行一次本脚本。
  安装包是「当前用户」安装，不需要管理员权限。

'@ -ForegroundColor Yellow
  Read-Host '按回车退出'
  exit 1
}

$exe = $found[0]
Write-Ok "已安装：$exe"

# ---------- 2. 合并猫配置 ----------
Write-Step '写入自定义猫（捏捏 / 面面）'
$appData = Join-Path $env:APPDATA 'kuro-cat-pet'
if (-not (Test-Path $appData)) { New-Item -ItemType Directory -Path $appData -Force | Out-Null }
$catsPath = Join-Path $appData 'cats.json'

# PowerShell 的 ConvertTo-Json 直接把数组喂进去会产出 {"value":[...],"Count":N} 这种包装，
# 所以这里逐个对象序列化再手工拼成数组，任何 PowerShell 版本结果都干净。
function ConvertTo-JsonArrayText($items) {
  $parts = @()
  foreach ($it in @($items)) {
    if ($null -eq $it) { continue }
    $parts += ($it | ConvertTo-Json -Depth 12 -Compress)
  }
  return ('[' + ($parts -join ',') + ']')
}

$incoming = @(Get-Content (Join-Path $here 'cats.json') -Raw -Encoding UTF8 | ConvertFrom-Json | ForEach-Object { $_ })
$existing = @()
if (Test-Path $catsPath) {
  Copy-Item $catsPath "$catsPath.bak" -Force
  Write-Ok '已备份原 cats.json 到 cats.json.bak'
  try {
    $raw = Get-Content $catsPath -Raw -Encoding UTF8
    if ($raw.Trim()) {
      # 只认真正带 id 的对象，历史上被写坏的 {"value":...,"Count":...} 外壳会被丢掉
      $existing = @($raw | ConvertFrom-Json | ForEach-Object { $_ } | Where-Object {
        $_ -and ($_.PSObject.Properties.Name -contains 'id') -and $_.id
      })
    }
  } catch {
    Write-Warn2 '原 cats.json 解析失败，将按新文件重建（备份仍在 cats.json.bak）'
  }
}

$incomingIds = @($incoming | ForEach-Object { $_.id })
$kept = @($existing | Where-Object { $incomingIds -notcontains $_.id })
$merged = @($kept) + @($incoming)

$jsonText = ConvertTo-JsonArrayText $merged
# 必须无 BOM 写入：Rust 侧 serde_json 不会跳过 BOM，带 BOM 会让整个 cats.json 解析失败
[System.IO.File]::WriteAllText($catsPath, $jsonText, (New-Object System.Text.UTF8Encoding($false)))

# 写完自检：解析不出来或条目数不对就回滚，绝不把坏文件留在原地
try {
  $check = @(Get-Content $catsPath -Raw -Encoding UTF8 | ConvertFrom-Json | ForEach-Object { $_ })
  if ($check.Count -lt $incoming.Count) { throw "只解析出 $($check.Count) 条" }
  if (@($check | Where-Object { -not $_.id }).Count -gt 0) { throw '存在缺少 id 的条目' }
  Write-Ok ("当前自定义猫：{0}" -f (($check | ForEach-Object { $_.name }) -join '、'))
} catch {
  Write-Warn2 "写入校验失败：$($_.Exception.Message)"
  if (Test-Path "$catsPath.bak") {
    Copy-Item "$catsPath.bak" $catsPath -Force
    Write-Warn2 '已回滚到 cats.json.bak'
  }
}

# ---------- 3. 设置当前猫 + 2D + 交接动画 ----------
Write-Step '设置默认显示猫与交接动画'
$settingsPath = Join-Path $appData 'settings.json'
$settings = $null
if (Test-Path $settingsPath) {
  try { $settings = Get-Content $settingsPath -Raw -Encoding UTF8 | ConvertFrom-Json } catch { $settings = $null }
}
if ($null -eq $settings) {
  $settings = [pscustomobject]@{}
}

function Set-Prop($obj, $name, $value) {
  if ($obj.PSObject.Properties.Name -contains $name) { $obj.$name = $value }
  else { $obj | Add-Member -NotePropertyName $name -NotePropertyValue $value -Force }
}

# 先把缺失字段补齐：Rust 侧 AppSettings 里 x/y/scale/alwaysOnTop 等没有 serde 默认值，
# 少任何一个都会整体解析失败，应用回退到默认设置（猫变回经典小黑猫）。
$defaults = [ordered]@{
  x = $null
  y = $null
  scale = 1.0
  opacity = 1.0
  alwaysOnTop = $true
  clickThroughLocked = $false
  showKeyBubbles = $true
  soundEnabled = $true
  typingSoundEnabled = $false
  autostart = $false
  catBreed = 'black'
  mcpEnabled = $true
  mcpPort = 27420
  keyboardLayout = '65'
  keyboardOrientation = 'cat'
  privacyPasswordGuard = $true
  tailKeyMode = 'smart'
  tailKeyIds = @('enter', 'space', 'bs', 'esc')
  obsEnabled = $false
  obsPort = 27421
  obsHidePet = $false
  liveCaptureEnabled = $false
  liveChromaColor = 'blue'
  liveHidePet = $false
  renderMode = '2d'
  collarColor = 'none'
  headphoneMode = 'off'
  fpsCap = 0
  language = 'auto'
  shiftAnimation = $true
  shiftVoice = $true
}
foreach ($k in $defaults.Keys) {
  if (-not ($settings.PSObject.Properties.Name -contains $k)) {
    Set-Prop $settings $k $defaults[$k]
  }
}

Set-Prop $settings 'catBreed' 'nienie'
Set-Prop $settings 'renderMode' '2d'
Set-Prop $settings 'shiftAnimation' $true
Set-Prop $settings 'shiftVoice' $true
$settingsJson = $settings | ConvertTo-Json -Depth 12
# 同样必须无 BOM：带 BOM 时 Rust 侧解析失败，应用会整体回退到默认设置（猫变成经典小黑猫）
[System.IO.File]::WriteAllText($settingsPath, $settingsJson, (New-Object System.Text.UTF8Encoding($false)))
Write-Ok '默认猫 = 捏捏；渲染 = 2D；交接动画 + 换班叫声 = 开'

# ---------- 4. 结束 ----------
Write-Step '启动 KuroCat'
Write-Host @'

  好了。接下来可以这么玩：

    · 右键小猫 →「外观与动效 → 猫咪品种」里选「面面」，
      新猫会从左边走进来、和捏捏顶额头、再替换上去。
    · 想换回捏捏，选回「捏捏」即可。

  也可以用 AI 客户端（Claude / Cursor / 豆包等）通过 MCP 指挥它：
    配置文件在 edition/mcp.json，里面有现成的 JSON。

'@ -ForegroundColor Gray

$answer = Read-Host '现在启动 KuroCat 吗？(Y/n)'
if ($answer -ne 'n' -and $answer -ne 'N') {
  Start-Process $exe
  Write-Ok '已启动'
}
Write-Host "`n完成。" -ForegroundColor Green
Read-Host '按回车关闭'

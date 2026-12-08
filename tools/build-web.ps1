# 重新生成网页版（docs/），GitHub Pages 直接托管这个目录
# 用法：pwsh -File tools/build-web.ps1

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$docs = Join-Path $root 'docs'
$utf8 = New-Object System.Text.UTF8Encoding($false)

if (Test-Path $docs) { Remove-Item -Recurse -Force $docs }
New-Item -ItemType Directory -Force -Path $docs, (Join-Path $docs 'styles'), (Join-Path $docs 'data\systems'), (Join-Path $docs 'assets\wallpapers') | Out-Null

# 界面代码与样式
Copy-Item (Join-Path $root 'src\*') $docs -Recurse -Force
# 展品数据（8 个分厅）
Copy-Item (Join-Path $root 'data\systems\*.json') (Join-Path $docs 'data\systems') -Force
# 已有的纯色桌面底图（真实壁纸补齐后也放 assets\wallpapers，一并复制）
Copy-Item (Join-Path $root 'assets\wallpapers\*') (Join-Path $docs 'assets\wallpapers') -Force -ErrorAction SilentlyContinue

# Electron 里入口在 src/，所以代码里用 ../ 回退到仓库根；网页里 docs 就是站点根，改成 ./
foreach ($f in @((Join-Path $docs 'app.js'), (Join-Path $docs 'desktop.js'))) {
  $t = [System.IO.File]::ReadAllText($f)
  $t = $t.Replace("const BASE = '../';", "const BASE = './';")
  $t = $t.Replace("fetch('../data/systems/'", "fetch('./data/systems/'")
  [System.IO.File]::WriteAllText($f, $t, $utf8)
}

# 关掉 Jekyll，避免下划线开头的文件被吞
[System.IO.File]::WriteAllText((Join-Path $docs '.nojekyll'), '', $utf8)

$files = Get-ChildItem $docs -Recurse -File
'网页版已生成：{0} 个文件，{1:N1} KB' -f $files.Count, (($files | Measure-Object Length -Sum).Sum / 1KB)
'本地预览：node tools/serve-web.js 然后打开 http://127.0.0.1:8787/'
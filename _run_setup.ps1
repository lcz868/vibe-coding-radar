$env:GITHUB_USER = "lcz868"
$env:GITHUB_TOKEN = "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"
Set-Location "E:\桌面\Codex\vibe-coding-radar-main"

# 初始化 Git
if (-not (Test-Path '.git')) {
    git init
}
git checkout -B main

# 添加远程仓库
$remoteList = git remote
$remoteUrl = "https://github.com/${env:GITHUB_USER}/vibe-coding-radar.git"
if ($remoteList -contains 'origin') {
    git remote set-url origin $remoteUrl
} else {
    git remote add origin $remoteUrl
}

# 提交
$status = git status --porcelain
if ($status) {
    git add -A
    git commit -m 'Initial commit: Vibe Coding Radar'
} else {
    Write-Host '没有检测到文件变更，跳过首次提交。' -ForegroundColor Yellow
}

# 推送
$authToken = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${env:GITHUB_USER}:${env:GITHUB_TOKEN}"))
git -c "http.https://github.com/.extraheader=Authorization: Basic $authToken" push -u origin main

Write-Host '代码已推送到 GitHub！' -ForegroundColor Green
Write-Host "https://github.com/${env:GITHUB_USER}/vibe-coding-radar" -ForegroundColor Cyan

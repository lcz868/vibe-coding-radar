# Vibe Coding雷达 — 首次设置（非交互式版本）
$ErrorActionPreference = 'Stop'
$projectPath = 'E:\桌面\Codex\vibe-coding-radar-main'
$repoName = 'vibe-coding-radar'
$branchName = 'main'
$gitHubUser = $env:GITHUB_USER
$gitHubToken = $env:GITHUB_TOKEN

if (-not $gitHubUser -or -not $gitHubToken) {
    Write-Host '请先设置环境变量 GITHUB_USER 和 GITHUB_TOKEN' -ForegroundColor Red
    exit 1
}

Set-Location $projectPath

# 初始化 Git
if (-not (Test-Path '.git')) {
    git init
}
git checkout -B $branchName

# 创建 GitHub 仓库
$headers = @{
    Authorization = "Bearer $gitHubToken"
    Accept = 'application/vnd.github+json'
    'Content-Type' = 'application/json; charset=utf-8'
}
$body = @{
    name = $repoName
    description = 'Vibe Coding雷达 - 每周帮新手找到值得做、做得出来、做完有反馈的 AI 项目'
    private = $false
    auto_init = $false
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri 'https://api.github.com/user/repos' -Method Post -Headers $headers -Body $body
    Write-Host ('GitHub 仓库已创建：' + $response.html_url) -ForegroundColor Green
} catch {
    Write-Warning '仓库创建失败，可能已存在，将继续配置远程仓库。'
}

# 添加远程仓库
$remoteUrl = "https://github.com/${gitHubUser}/${repoName}.git"
$remoteList = git remote
if ($remoteList -contains 'origin') {
    git remote set-url origin $remoteUrl
} else {
    git remote add origin $remoteUrl
}
Write-Host '远程仓库 origin 已设置' -ForegroundColor Green

# 首次提交
$status = git status --porcelain
if ($status) {
    git add -A
    git commit -m 'Initial commit: Vibe Coding Radar'
} else {
    Write-Host '没有检测到文件变更，跳过首次提交。' -ForegroundColor Yellow
}

# 推送
$authToken = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${gitHubUser}:${gitHubToken}"))
git -c "http.https://github.com/.extraheader=Authorization: Basic $authToken" push -u origin $branchName

Write-Host '代码已推送到 GitHub！' -ForegroundColor Green
Write-Host "https://github.com/${gitHubUser}/${repoName}" -ForegroundColor Cyan

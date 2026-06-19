# 读取仓库路径文件
$repos = Get-Content -Path .\repos.txt

foreach ($repo in $repos) {
    Write-Output "Pulling $repo"
    Set-Location -Path $repo
    git pull
    Set-Location -Path (Split-Path -Parent $PSCommandPath)
}

Write-Output "操作完成。"

Write-Output "按任意键关闭窗口..."
$null = $host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
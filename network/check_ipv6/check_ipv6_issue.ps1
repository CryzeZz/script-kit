# IPv6 网络诊断工具 (PowerShell)
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  IPv6 网络诊断工具 (PowerShell)" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "[1/5] 检测 IPv6 协议状态..." -ForegroundColor Yellow
$ipv6Ifs = Get-NetAdapterBinding -ComponentID ms_tcpip6 | Where-Object Enabled
if ($ipv6Ifs) {
    Write-Host "    IPv6 已启用：" -ForegroundColor Green
    $ipv6Ifs | ForEach-Object { Write-Host "      $($_.Name)" }
} else {
    Write-Host "    [!] 未检测到启用 IPv6 的适配器。" -ForegroundColor Red
}

Write-Host ""
Write-Host "[2/5] 检测 IPv6 DNS 配置..." -ForegroundColor Yellow
$ipv6Dns = Get-DnsClientServerAddress -AddressFamily IPv6 | Where-Object ServerAddresses
if ($ipv6Dns) {
    $ipv6Dns | ForEach-Object {
        Write-Host "    $($_.InterfaceAlias): $($_.ServerAddresses -join ', ')"
    }
} else {
    Write-Host "    [!] 未配置 IPv6 DNS 服务器。" -ForegroundColor Red
}

Write-Host ""
Write-Host "[3/5] 检测 IPv6 DNS 解析 (AAAA 记录)..." -ForegroundColor Yellow
try {
    $aaaa = Resolve-DnsName -Name ipv6-test.com -Type AAAA -ErrorAction Stop
    Write-Host "    成功解析 AAAA 记录: $($aaaa.IPAddress)" -ForegroundColor Green
} catch {
    Write-Host "    [!] 无法解析 ipv6-test.com 的 AAAA 记录。" -ForegroundColor Red
}

Write-Host ""
Write-Host "[4/5] 对比 IPv4 DNS 解析..." -ForegroundColor Yellow
try {
    $a = Resolve-DnsName -Name ipv6-test.com -Type A -ErrorAction Stop
    Write-Host "    IPv4 解析正常: $($a.IPAddress)" -ForegroundColor Green
} catch {
    Write-Host "    [!] IPv4 解析也有问题，可能是通用 DNS 故障。" -ForegroundColor Red
}

Write-Host ""
Write-Host "[5/5] 检测 IPv6 外网连通性..." -ForegroundColor Yellow
$v6Test = Test-Connection -ComputerName ipv6.google.com -Count 2 -IPv6 -ErrorAction SilentlyContinue
if ($v6Test -and ($v6Test | Where-Object StatusCode -eq 0)) {
    Write-Host "    IPv6 外网连通正常。" -ForegroundColor Green
} else {
    $v6Test2 = Test-Connection -ComputerName 240c::6666 -Count 2 -ErrorAction SilentlyContinue
    if ($v6Test2 -and ($v6Test2 | Where-Object StatusCode -eq 0)) {
        Write-Host "    IPv6 连通正常，但域名解析可能有问题。" -ForegroundColor Yellow
    } else {
        Write-Host "    [!] IPv6 外网不通，可能是路由或 ISP 问题。" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  诊断完成。请根据上方 [!] 标记排查问题。" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

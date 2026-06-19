@echo off
chcp 65001 >nul
echo ==========================================
echo   IPv6 网络诊断工具 (Windows CMD)
echo ==========================================
echo.

echo [1/5] 检测 IPv6 协议状态...
netsh interface ipv6 show interfaces | findstr /C:"已连接" >nul
if %errorlevel% equ 0 (
    echo    IPv6 已启用并在接口上处于连接状态。
) else (
    echo    [!] 未检测到已连接的 IPv6 接口。
)

echo.
echo [2/5] 检测 IPv6 DNS 配置...
ipconfig /all | findstr /C:"IPv6" /C:"DNS" 2>nul
if %errorlevel% neq 0 (
    echo    [!] 未检测到 IPv6 DNS 服务器配置。
)

echo.
echo [3/5] 检测 IPv6 DNS 解析 (AAAA 记录)...
nslookup -type=AAAA ipv6-test.com 2>nul
if %errorlevel% equ 0 (
    echo    成功解析到 ipv6-test.com 的 AAAA 记录。
) else (
    echo    [!] 无法解析 ipv6-test.com 的 AAAA 记录。
)

echo.
echo [4/5] 对比 IPv4 DNS 解析...
nslookup -type=A ipv6-test.com 2>nul
if %errorlevel% equ 0 (
    echo    IPv4 解析正常。
) else (
    echo    [!] IPv4 解析也有问题，可能为通用 DNS 故障。
)

echo.
echo [5/5] 检测 IPv6 外网连通性...
ping -n 2 ipv6.google.com 2>nul
if %errorlevel% equ 0 (
    echo    IPv6 外网连通正常。
) else (
    ping -n 2 240c::6666 2>nul
    if %errorlevel% equ 0 (
        echo    IPv6 连通正常，但域名解析可能存在问题。
    ) else (
        echo    [!] IPv6 外网不通，可能为路由或 ISP 问题。
    )
)

echo.
echo ==========================================
echo   诊断完成。请根据上方 [!] 标记排查问题。
echo ==========================================
pause

# check_ipv6（IPv6 连通性诊断）

## 诊断场景

**典型问题：** 网速正常，但网页打开慢，第一次打不开 / 刷新后秒开。

**根因：** IPv6 DNS 解析成功，但网络层 IPv6 不可达。浏览器先尝试 IPv6 连接，等待超时（3s+）后才回退 IPv4。

## 检测项

1. IPv6 协议栈是否启用
2. 当前 DNS 服务器配置
3. IPv6 DNS 解析（AAAA 记录）
4. IPv4 DNS 解析耗时对比
5. IPv6 实际连通性（ping6）
6. 输出结论 + 修复方案

## 用法

**Windows (CMD)：**
```cmd
check_ipv6_issue.bat
```

**Windows (PowerShell，推荐)：**
```powershell
.\check_ipv6_issue.ps1
```

**Linux：**
```bash
chmod +x check_ipv6_issue.sh
./check_ipv6_issue.sh
```

## 文件说明

| 文件 | 说明 |
|------|------|
| `check_ipv6_issue.bat` | CMD 批处理版 |
| `check_ipv6_issue.ps1` | PowerShell 版（推荐） |
| `check_ipv6_issue.sh` | Linux Shell 版 |

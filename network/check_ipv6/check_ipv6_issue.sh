#!/bin/bash
# IPv6 网络诊断工具 (Linux)

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}=========================================="
echo -e "  IPv6 网络诊断工具 (Linux)"
echo -e "==========================================${NC}"
echo ""

echo -e "${YELLOW}[1/5] 检测 IPv6 协议状态...${NC}"
if ip -6 addr show scope global | grep -q inet6; then
    echo -e "    ${GREEN}IPv6 全局地址已配置：${NC}"
    ip -6 addr show scope global | grep inet6 | awk '{print "      "$2" ("$NF")"}'
elif [ -f /proc/net/if_inet6 ] && [ -s /proc/net/if_inet6 ]; then
    echo -e "    ${YELLOW}IPv6 已启用但无全局地址。${NC}"
else
    echo -e "    ${RED}[!] IPv6 未启用。${NC}"
fi

echo ""
echo -e "${YELLOW}[2/5] 检测 IPv6 DNS 配置...${NC}"
if grep -q "nameserver.*:" /etc/resolv.conf 2>/dev/null; then
    grep "nameserver.*:" /etc/resolv.conf | sed "s/^/    /"
else
    echo -e "    ${RED}[!] 未检测到 IPv6 DNS 服务器。${NC}"
fi

echo ""
echo -e "${YELLOW}[3/5] 检测 IPv6 DNS 解析 (AAAA 记录)...${NC}"
if command -v dig &>/dev/null; then
    if dig +short AAAA ipv6-test.com | grep -q ":"; then
        echo -e "    ${GREEN}成功解析 AAAA 记录：${NC}"
        dig +short AAAA ipv6-test.com | sed "s/^/      /"
    else
        echo -e "    ${RED}[!] 无法解析 ipv6-test.com 的 AAAA 记录。${NC}"
    fi
elif command -v nslookup &>/dev/null; then
    if nslookup -type=AAAA ipv6-test.com 2>/dev/null | grep -q "AAAA"; then
        echo -e "    ${GREEN}成功解析到 ipv6-test.com 的 AAAA 记录。${NC}"
    else
        echo -e "    ${RED}[!] 无法解析 ipv6-test.com 的 AAAA 记录。${NC}"
    fi
else
    echo -e "    ${YELLOW}[!] 未安装 dig 或 nslookup，跳过 DNS 解析检测。${NC}"
fi

echo ""
echo -e "${YELLOW}[4/5] 对比 IPv4 DNS 解析...${NC}"
if command -v dig &>/dev/null; then
    if dig +short A ipv6-test.com | grep -q "\."; then
        echo -e "    ${GREEN}IPv4 解析正常。${NC}"
    else
        echo -e "    ${RED}[!] IPv4 解析也有问题，可能是通用 DNS 故障。${NC}"
    fi
elif command -v nslookup &>/dev/null; then
    if nslookup ipv6-test.com 2>/dev/null | grep -q "Address"; then
        echo -e "    ${GREEN}IPv4 解析正常。${NC}"
    else
        echo -e "    ${RED}[!] IPv4 解析也有问题。${NC}"
    fi
else
    echo -e "    ${YELLOW}[!] 未安装 dig 或 nslookup，跳过。${NC}"
fi

echo ""
echo -e "${YELLOW}[5/5] 检测 IPv6 外网连通性...${NC}"
if ping6 -c 2 ipv6.google.com &>/dev/null; then
    echo -e "    ${GREEN}IPv6 外网连通正常。${NC}"
elif ping6 -c 2 240c::6666 &>/dev/null; then
    echo -e "    ${YELLOW}IPv6 连通正常，但域名解析可能有问题。${NC}"
else
    echo -e "    ${RED}[!] IPv6 外网不通，可能是路由或 ISP 问题。${NC}"
fi

echo ""
echo -e "${CYAN}=========================================="
echo -e "  诊断完成。请根据上方 [!] 标记排查问题。"
echo -e "==========================================${NC}"

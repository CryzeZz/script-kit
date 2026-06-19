# ==========================================
# SVN 统计工具 
# ==========================================

# 1. 环境设置
$Host.UI.RawUI.WindowTitle = "SVN 智能统计工具"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8 
Clear-Host

# ==========================================
# 【重要】函数定义必须放在调用之前
# ==========================================

function Show-DiffDetail {
    param (
        [string]$Revision,
        [string]$TargetPath = "."
    )

    Write-Host ""
    Write-Host "🔍 正在获取 r$Revision 对比详情..." -ForegroundColor Yellow

    try {
        $diffOutput = svn diff -c $Revision $TargetPath 2>$null
        if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($diffOutput)) {
            Write-Host "   (无差异内容)" -ForegroundColor DarkGray
            return
        }

        $lines = $diffOutput -split "`r?`n"

        # 按 svn diff 的文件块分割 (以 Index: / --- / +++ 为边界)
        $currentFile = ""
        $fileBlocks = [ordered]@{}

        foreach ($line in $lines) {
            if ($line -match '^Index:\s+(.+)') {
                $currentFile = $Matches[1].Trim()
                if (-not $fileBlocks.Contains($currentFile)) {
                    $fileBlocks[$currentFile] = @{ Added = @(); Removed = @() }
                }
            } elseif ($currentFile -ne "") {
                if ($line -match '^\+' -and $line -notmatch '^\+\+\+') {
                    $fileBlocks[$currentFile].Added += $line.Substring(1)
                } elseif ($line -match '^-' -and $line -notmatch '^---') {
                    $fileBlocks[$currentFile].Removed += $line.Substring(1)
                }
            }
        }

        if ($fileBlocks.Count -eq 0) {
            Write-Host "   (无差异内容)" -ForegroundColor DarkGray
            return
        }

        Write-Host "==========================================" -ForegroundColor Cyan
        Write-Host "   📄 对比详情 (版本: r$Revision)" -ForegroundColor Green
        Write-Host "==========================================" -ForegroundColor Cyan

        foreach ($file in $fileBlocks.Keys) {
            $block = $fileBlocks[$file]
            $shortName = if ($file.Length -gt 60) { "..." + $file.Substring($file.Length - 57) } else { $file }

            Write-Host ""
            Write-Host "📂 $shortName" -ForegroundColor White
            Write-Host "   🟢 +$($block.Added.Count)  🔴 -$($block.Removed.Count)" -ForegroundColor Gray

            # 显示删除行（红色）
            if ($block.Removed.Count -gt 0) {
                foreach ($r in $block.Removed) {
                    if ($r.Trim() -eq "") {
                        Write-Host "   - (空行)" -ForegroundColor DarkRed
                    } else {
                        Write-Host "   - $($r.TrimEnd())" -ForegroundColor DarkRed
                    }
                }
            }

            # 显示新增行（绿色）
            if ($block.Added.Count -gt 0) {
                foreach ($a in $block.Added) {
                    if ($a.Trim() -eq "") {
                        Write-Host "   + (空行)" -ForegroundColor DarkGreen
                    } else {
                        Write-Host "   + $($a.TrimEnd())" -ForegroundColor DarkGreen
                    }
                }
            }
        }

        Write-Host ""
        Write-Host "==========================================" -ForegroundColor Cyan

    } catch {
        Write-Host "❌ 获取对比详情失败: $_" -ForegroundColor Red
    }
}

function Show-RecentLogs {
    param (
        [int]$Count = 10,
        [string]$TargetPath = "."
    )

    Write-Host ""
    Write-Host "📋 正在获取最近 $Count 条提交记录..." -ForegroundColor Yellow
    
    try {
        $xmlData = svn log -l $Count --xml $TargetPath --non-interactive 2>$null
        if ($LASTEXITCODE -ne 0) { throw "SVN 命令失败" }
        
        [xml]$doc = $xmlData
        $entries = $doc.log.logentry

        if (-not $entries -or $entries.Count -eq 0) {
            Write-Host "⚠️ 未找到任何提交记录。" -ForegroundColor Yellow
            return
        }

        Write-Host "==========================================" -ForegroundColor Cyan
        Write-Host "   🕒 最近 $Count 次提交概览" -ForegroundColor White
        Write-Host "==========================================" -ForegroundColor Cyan
        Write-Host ""
        
        Write-Host ("{0,-8} {1,-15} {2,-25} {3}" -f "版本", "作者", "时间", "提交说明摘要") -ForegroundColor Cyan
        Write-Host "--------------------------------------------------------------------------------" -ForegroundColor DarkGray

        foreach ($entry in $entries) {
            $rev = $entry.revision
            $auth = $entry.author
            $timeStr = ""
            try {
                $dt = [datetime]::Parse($entry.date)
                $timeStr = $dt.ToString("MM-dd HH:mm")
            } catch {
                $timeStr = $entry.date.Substring(0, 10)
            }
            
            $rawMsg = $entry.msg
            if ([string]::IsNullOrWhiteSpace($rawMsg)) {
                $summary = "(无说明)"
            } else {
                $firstLine = ($rawMsg -split "`n")[0]
                if ($firstLine.Length -gt 40) {
                    $summary = $firstLine.Substring(0, 37) + "..."
                } else {
                    $summary = $firstLine
                }
            }

            Write-Host ("{0,-8} {1,-15} {2,-25} {3}" -f "r$rev", $auth, $timeStr, $summary) -ForegroundColor White
        }
        
        Write-Host ""
        Write-Host "💡 提示: 输入上方的版本号可查看详细统计。" -ForegroundColor Gray
        Write-Host "==========================================" -ForegroundColor Cyan

    } catch {
        Write-Host "❌ 获取列表失败: $_" -ForegroundColor Red
    }
}

# 欢迎界面
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "   SVN 智能统计工具 (Smart Mode)" -ForegroundColor White
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "💡 操作指南:"
Write-Host "   - 直接按【回车】: 查看最近 10 次提交概览"
Write-Host "   - 输入【版本号】: 查看该版本详细统计"
Write-Host "   - 输入【版本号 --d】: 查看统计 + 每个文件的增删行对比详情"
Write-Host "   - 输入 'q'      : 退出程序"
Write-Host ""

# 检查 SVN 命令
try {
    $null = Get-Command svn -ErrorAction Stop
} catch {
    Write-Host "❌ 错误: 未找到 'svn' 命令!" -ForegroundColor Red
    Read-Host "按回车键退出"; exit
}

$TargetPath = "."
$running = $true
$firstRun = $true

while ($running) {
    
    if ($firstRun) {
        Write-Host "------------------------------------------" -ForegroundColor DarkGray
        $InputRev = Read-Host "请输入版本号 (或直接回车查看最近 10 条)"
        $firstRun = $false
    } else {
        Write-Host "------------------------------------------" -ForegroundColor DarkGray
        $InputRev = Read-Host "请输入新版本号 (或回车退出 / 输入 'list' 重看列表)"
    }

    if ($InputRev -eq "q" -or $InputRev -eq "quit" -or $InputRev -eq "exit") {
        $running = $false
        continue
    }

    if ([string]::IsNullOrWhiteSpace($InputRev)) {
        Show-RecentLogs -Count 10 -TargetPath $TargetPath
        continue
    }

    if ($InputRev -eq "list" -or $InputRev -eq "l" -or $InputRev -eq "recent") {
        Show-RecentLogs -Count 10 -TargetPath $TargetPath
        continue
    }

    if (-not ($InputRev -match '^\d+(\s+--d)?$')) {
        Write-Host "❌ 无效输入: 请输入纯数字版本号，如 4583 或 4583 --d" -ForegroundColor Red
        continue
    }

    # 解析版本号和 --d 标志
    $ShowDetail = $InputRev -match '--d'
    $Revision = ($InputRev -split '\s+')[0]
    Write-Host ""
    Write-Host "🔍 正在分析版本 r$Revision ..." -ForegroundColor Yellow
    
    $xmlOutput = ""
    $fetchSuccess = $true
    
    try {
        $xmlOutput = svn log -v -r $Revision $TargetPath --xml --non-interactive 2>$null
        if ($LASTEXITCODE -ne 0) { throw "SVN 命令执行失败" }
        if ([string]::IsNullOrWhiteSpace($xmlOutput)) { throw "SVN 返回空数据" }
    } catch {
        Write-Host "❌ 获取失败: $_" -ForegroundColor Red
        $fetchSuccess = $false
    }

    if ($fetchSuccess) {
        $author = ""
        $date = ""
        $msg = ""
        $changedFiles = @()

        try {
            [xml]$xmlDoc = $xmlOutput
            $entry = $xmlDoc.log.logentry
            
            if (-not $entry) { throw "未找到版本记录" }

            $author = $entry.author
            $date = $entry.date
            $msg = $entry.msg
            
            if ($entry.paths) {
                if ($entry.paths.path -is [System.Xml.XmlElement]) {
                    $p = $entry.paths.path
                    $pathVal = $p.InnerText.Trim()
                    if ($pathVal.StartsWith("/")) { $pathVal = $pathVal.Substring(1) }
                    $changedFiles += @{ Path = $pathVal; Action = $p.action }
                }
                elseif ($entry.paths.path -is [Array]) {
                    foreach ($p in $entry.paths.path) {
                        $pathVal = $p.InnerText.Trim()
                        if ($pathVal.StartsWith("/")) { $pathVal = $pathVal.Substring(1) }
                        $changedFiles += @{ Path = $pathVal; Action = $p.action }
                    }
                }
            }
        } catch {
            Write-Host "⚠️ 解析异常: $_" -ForegroundColor Yellow
        }

        $countAdded = 0
        $countRemoved = 0
        $netChange = 0

        try {
            $diffOutput = svn diff -c $Revision $TargetPath 2>$null
            if ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace($diffOutput)) {
                $lines = $diffOutput -split "`n"
                $countAdded = ($lines | Where-Object { $_ -match '^\+' -and $_ -notmatch '^\+\+\+' } | Measure-Object).Count
                $countRemoved = ($lines | Where-Object { $_ -match '^-' -and $_ -notmatch '^---' } | Measure-Object).Count
                $netChange = $countAdded - $countRemoved
            }
        } catch {}

        # --- 展示结果 ---
        Write-Host "==========================================" -ForegroundColor Cyan
        Write-Host "   📊 详细报告 (版本: r$Revision)" -ForegroundColor Green
        Write-Host "==========================================" -ForegroundColor Cyan
        Write-Host ""

        Write-Host "👤 提交者 : $author" -ForegroundColor Gray
        try {
            $dt = [datetime]::Parse($date)
            Write-Host "🕒 时间   : $($dt.ToString('yyyy-MM-dd HH:mm:ss'))" -ForegroundColor Gray
        } catch {
            Write-Host "🕒 时间   : $date" -ForegroundColor Gray
        }
        Write-Host ""

        Write-Host "📝 提交说明:" -ForegroundColor Yellow
        if ([string]::IsNullOrWhiteSpace($msg)) {
            Write-Host "   (无提交说明)" -ForegroundColor DarkGray
        } else {
            $msgLines = $msg -split "`n"
            foreach ($line in $msgLines) {
                Write-Host "   $line" -ForegroundColor White
            }
        }
        Write-Host ""

        Write-Host "📈 代码变动:" -ForegroundColor Cyan
        Write-Host "   🟢 新增行数 : $countAdded" -ForegroundColor Green
        Write-Host "   🔴 删除行数 : $countRemoved" -ForegroundColor Red
        Write-Host "   ----------------------------------------"
        $colorNet = if($netChange -gt 0){"Green"} elseif($netChange -lt 0){"Red"} else{"White"}
        Write-Host "   ⚡ 净增行数 : $netChange" -ForegroundColor $colorNet
        Write-Host ""

        # --- 文件列表 (美化版) ---
        Write-Host "📂 修改文件列表 (共 $($changedFiles.Count) 个):" -ForegroundColor Cyan
        Write-Host "   ----------------------------------------" -ForegroundColor DarkGray
        if ($changedFiles.Count -eq 0) {
            Write-Host "   (无文件变更)" -ForegroundColor DarkGray
        } else {
            foreach ($item in $changedFiles) {
                $actionChar = $item.Action
                $filePath = $item.Path
                $fColor = "Gray"
                $displayAction = "[$actionChar]"
                
                if ($actionChar -eq "A") { $fColor = "Green"; $displayAction = "[新增]" }
                elseif ($actionChar -eq "M") { $fColor = "Yellow"; $displayAction = "[修改]" }
                elseif ($actionChar -eq "D") { $fColor = "Red"; $displayAction = "[删除]" }
                elseif ($actionChar -eq "R") { $fColor = "Cyan"; $displayAction = "[替换]" }

                Write-Host "   $displayAction $filePath" -ForegroundColor $fColor
            }
        }
        
        # --- 🆕 新增：纯净复制版 ---
        if ($changedFiles.Count -gt 0) {
            Write-Host ""
            Write-Host "📋 纯净路径列表 (方便复制):" -ForegroundColor Magenta
            Write-Host "   ----------------------------------------" -ForegroundColor DarkGray
            foreach ($item in $changedFiles) {
                # 输出格式：/trunk/xxxx/xxxx.txt
                Write-Host "/$($item.Path)" -ForegroundColor White
            }
            Write-Host "   ----------------------------------------" -ForegroundColor DarkGray
        }

        Write-Host "==========================================" -ForegroundColor Cyan

        # 如果带 --d 标志，输出对比详情
        if ($ShowDetail) {
            Show-DiffDetail -Revision $Revision -TargetPath $TargetPath
        }
    }
}

Write-Host ""
Write-Host "👋 感谢使用，再见!" -ForegroundColor Cyan
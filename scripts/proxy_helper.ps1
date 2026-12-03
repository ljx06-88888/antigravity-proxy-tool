param(
    [ValidateSet('install', 'uninstall', 'status')]
    [string]$Action = 'install'
)

[Console]::InputEncoding  = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$ProxyEnvNames = @('HTTP_PROXY', 'HTTPS_PROXY', 'ALL_PROXY')
$NoProxyValue  = 'localhost,127.0.0.1,::1,*.local,10.*,192.168.*'

function Normalize-ProxyUrl {
    param([string]$RawInput)
    if ([string]::IsNullOrWhiteSpace($RawInput)) {
        return $null
    }
    $val = $RawInput.Trim()

    # 处理类似 "http=127.0.0.1:7890;https=127.0.0.1:7890" 的多协议格式
    if ($val -match '=') {
        $parts = $val -split ';'
        $picked = $null
        foreach ($p in $parts) {
            if ($p -match '^https=(.+)$') { $picked = $Matches[1].Trim(); break }
        }
        if (-not $picked) {
            foreach ($p in $parts) {
                if ($p -match '^http=(.+)$') { $picked = $Matches[1].Trim(); break }
            }
        }
        if (-not $picked) {
            foreach ($p in $parts) {
                if ($p -match '^socks=(.+)$') { $picked = 'socks5://' + $Matches[1].Trim(); break }
            }
        }
        if ($picked) { $val = $picked }
    }

    # 如果用户只输入了纯端口号（例如 7890 或 3067）
    if ($val -match '^\d{2,5}$') {
        return "http://127.0.0.1:$val"
    }

    # 如果缺少协议头，自动补全 http://
    if ($val -notmatch '^[a-zA-Z0-9+.-]+://') {
        $val = "http://$val"
    }

    return $val
}

function Get-SystemProxyInfo {
    $regPath = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
    $props = Get-ItemProperty -Path $regPath -ErrorAction SilentlyContinue
    $enabled = ($props.ProxyEnable -eq 1)
    $rawServer = $props.ProxyServer
    $normalized = Normalize-ProxyUrl -RawInput $rawServer
    return [PSCustomObject]@{
        Enabled    = $enabled
        RawServer  = $rawServer
        ProxyUrl   = $normalized
    }
}

function Test-ProxyConnectivity {
    param([string]$ProxyUrl)
    $curl = Get-Command curl.exe -ErrorAction SilentlyContinue
    if (-not $curl) {
        return [PSCustomObject]@{ Tested = $false; Ok = $false; Code = 'N/A' }
    }
    Write-Host "正在测试代理连通性 ($ProxyUrl)..." -ForegroundColor Cyan
    $code = & curl.exe -s -o NUL -w "%{http_code}" -x $ProxyUrl "https://www.google.com" --max-time 8 2>$null
    if ($code -match '^(200|204|301|302)$') {
        return [PSCustomObject]@{ Tested = $true; Ok = $true; Code = $code }
    }
    return [PSCustomObject]@{ Tested = $true; Ok = $false; Code = $code }
}

function Show-Header {
    param([string]$Title)
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "  $Title" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
}

function Show-Status {
    Show-Header "Antigravity 代理状态检查"

    $sys = Get-SystemProxyInfo
    Write-Host "[Windows 系统代理]" -ForegroundColor Yellow
    if ($sys.Enabled) {
        Write-Host "  状态 : 已开启" -ForegroundColor Green
        Write-Host "  地址 : $($sys.RawServer)"
    } else {
        Write-Host "  状态 : 未开启" -ForegroundColor DarkYellow
        if ($sys.RawServer) {
            Write-Host "  上次地址 : $($sys.RawServer)"
        }
    }

    Write-Host ""
    Write-Host "[当前用户环境变量]" -ForegroundColor Yellow
    $allNames = $ProxyEnvNames + @('NO_PROXY')
    $activeProxy = $null
    foreach ($name in $allNames) {
        $val = [Environment]::GetEnvironmentVariable($name, 'User')
        if ([string]::IsNullOrWhiteSpace($val)) {
            Write-Host ("  {0,-12} : (未设置)" -f $name) -ForegroundColor DarkGray
        } else {
            Write-Host ("  {0,-12} : {1}" -f $name, $val) -ForegroundColor Green
            if (-not $activeProxy -and $name -ne 'NO_PROXY') {
                $activeProxy = $val
            }
        }
    }

    Write-Host ""
    if ($activeProxy) {
        $test = Test-ProxyConnectivity -ProxyUrl $activeProxy
        if ($test.Tested) {
            if ($test.Ok) {
                Write-Host "  连通性测试 : 通过 (HTTP $($test.Code))" -ForegroundColor Green
            } else {
                Write-Host "  连通性测试 : 未通过 (HTTP $($test.Code))，请检查代理软件是否已启动。" -ForegroundColor Red
            }
        }
    } else {
        Write-Host "提示：尚未配置免 TUN 代理环境变量，请运行“一键配置免TUN代理.bat”。" -ForegroundColor Yellow
    }
    Write-Host ""
}

function Install-ProxyConfig {
    Show-Header "Antigravity 免 TUN 代理一键配置"

    $sys = Get-SystemProxyInfo
    $targetProxy = $null

    if ($sys.Enabled -and $sys.ProxyUrl) {
        Write-Host "已自动检测到当前 Windows 系统代理：" -ForegroundColor Green
        Write-Host "  $($sys.ProxyUrl)" -ForegroundColor White
        Write-Host ""
        $userInput = Read-Host "直接按 [回车] 使用该地址，或输入自定义端口/地址（如 7890 或 127.0.0.1:7890）"
        if ([string]::IsNullOrWhiteSpace($userInput)) {
            $targetProxy = $sys.ProxyUrl
        } else {
            $targetProxy = Normalize-ProxyUrl -RawInput $userInput
        }
    } else {
        Write-Host "未检测到已开启的 Windows 系统代理。" -ForegroundColor Yellow
        Write-Host "建议先打开你的代理软件并开启“系统代理”（不需要开 TUN 模式）。" -ForegroundColor Yellow
        Write-Host ""
        if ($sys.ProxyUrl) {
            Write-Host "检测到历史代理地址：$($sys.ProxyUrl)" -ForegroundColor DarkGray
        }
        $userInput = Read-Host "请手动输入代理端口或地址（如 7890 或 127.0.0.1:7890，直接回车退出）"
        if ([string]::IsNullOrWhiteSpace($userInput)) {
            Write-Host "已取消配置。" -ForegroundColor Yellow
            return
        }
        $targetProxy = Normalize-ProxyUrl -RawInput $userInput
    }

    if (-not $targetProxy) {
        Write-Host "代理地址无效，已退出。" -ForegroundColor Red
        return
    }

    Write-Host ""
    $test = Test-ProxyConnectivity -ProxyUrl $targetProxy
    if ($test.Tested) {
        if ($test.Ok) {
            Write-Host "代理连通性测试通过！(HTTP $($test.Code))" -ForegroundColor Green
        } else {
            Write-Host "警告：代理连通性测试未通过 (返回码: $($test.Code))。" -ForegroundColor Red
            Write-Host "可能原因：代理软件未启动、端口号不对或当前节点不可用。" -ForegroundColor Yellow
            $confirm = Read-Host "是否仍要写入该代理配置？输入 Y 继续，其他键取消"
            if ($confirm -notin @('Y', 'y')) {
                Write-Host "已取消配置。" -ForegroundColor Yellow
                return
            }
        }
    }

    Write-Host ""
    Write-Host "正在写入当前用户环境变量..." -ForegroundColor Cyan
    foreach ($name in $ProxyEnvNames) {
        [Environment]::SetEnvironmentVariable($name, $targetProxy, 'User')
    }
    [Environment]::SetEnvironmentVariable('NO_PROXY', $NoProxyValue, 'User')

    Write-Host ""
    Write-Host "配置成功！已写入以下用户环境变量：" -ForegroundColor Green
    foreach ($name in $ProxyEnvNames) {
        Write-Host ("  {0,-12} = {1}" -f $name, $targetProxy)
    }
    Write-Host ("  {0,-12} = {1}" -f 'NO_PROXY', $NoProxyValue)

    Write-Host ""
    Write-Host "【接下来请按以下 2 步操作】" -ForegroundColor Yellow
    Write-Host "  1. 在代理软件中关闭 TUN 模式，保持“系统代理”开启。"
    Write-Host "  2. 完全退出 Antigravity（包括右下角托盘图标），然后重新打开即可使用。"
    Write-Host ""
}

function Uninstall-ProxyConfig {
    Show-Header "一键还原 Antigravity 代理配置"

    $allNames = $ProxyEnvNames + @('NO_PROXY')
    foreach ($name in $allNames) {
        [Environment]::SetEnvironmentVariable($name, $null, 'User')
    }

    Write-Host "已清除以下当前用户环境变量：" -ForegroundColor Green
    foreach ($name in $allNames) {
        Write-Host "  - $name"
    }
    Write-Host ""
    Write-Host "还原完成！请重启 Antigravity 或命令行窗口使其生效。" -ForegroundColor Yellow
    Write-Host ""
}

switch ($Action) {
    'install'   { Install-ProxyConfig }
    'uninstall' { Uninstall-ProxyConfig }
    'status'    { Show-Status }
}

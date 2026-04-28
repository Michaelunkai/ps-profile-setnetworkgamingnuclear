$__extractedFunctionName = '_SetNetworkGamingNuclear'
$__extractedCommandName = '_SetNetworkGamingNuclear'
$__extractedScriptPath = $PSCommandPath
$__extractedArgs = @($args)
if ($__extractedArgs -contains '-SelfTest') {
    [pscustomobject]@{
        Function = $__extractedFunctionName
        Command = $__extractedCommandName
        Script = $__extractedScriptPath
        Exists = [bool](Test-Path -LiteralPath $__extractedScriptPath)
        Mode = 'SelfTest'
    } | ConvertTo-Json -Compress
    return
}

function _SetNetworkGamingNuclear {
    # TCP/IP nuclear for gaming
    netsh int tcp set global autotuninglevel=normal 2>&1 | Out-Null
    netsh int tcp set global ecncapability=disabled 2>&1 | Out-Null
    netsh int tcp set global timestamps=disabled 2>&1 | Out-Null
    netsh int tcp set global rss=enabled 2>&1 | Out-Null
    netsh int tcp set global rsc=disabled 2>&1 | Out-Null
    netsh int tcp set global nonsackrttresiliency=disabled 2>&1 | Out-Null
    netsh int tcp set global maxsynretransmissions=2 2>&1 | Out-Null
    netsh int tcp set global initialRto=2000 2>&1 | Out-Null
    netsh int tcp set global fastopen=enabled 2>&1 | Out-Null
    netsh int tcp set global fastopenfallback=enabled 2>&1 | Out-Null
    netsh int ip set global taskoffload=enabled 2>&1 | Out-Null
    netsh int ip set global neighborcachelimit=100 2>&1 | Out-Null
    netsh int ip set global routecachelimit=128 2>&1 | Out-Null
    # Disable Nagle's algorithm on all adapters
    $tcpPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
    if (Test-Path $tcpPath) {
        Get-ChildItem $tcpPath -ErrorAction SilentlyContinue | ForEach-Object {
            Set-ItemProperty -Path $_.PSPath -Name "TcpAckFrequency" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $_.PSPath -Name "TCPNoDelay" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $_.PSPath -Name "TcpDelAckTicks" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        }
    }
    # Global Nagle disable
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "TcpAckFrequency" /t REG_DWORD /d 1 /f 2>$null
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "TCPNoDelay" /t REG_DWORD /d 1 /f 2>$null
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "DefaultTTL" /t REG_DWORD /d 64 /f 2>$null
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "Tcp1323Opts" /t REG_DWORD /d 1 /f 2>$null
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "MaxConnectionsPerServer" /t REG_DWORD /d 0 /f 2>$null
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "MaxConnectionsPer1_0Server" /t REG_DWORD /d 0 /f 2>$null
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "SackOpts" /t REG_DWORD /d 1 /f 2>$null
    # Interrupt moderation OFF + RSS on for all active NICs
    Get-NetAdapter | Where-Object { $_.Status -eq "Up" } | ForEach-Object {
        $n = $_.Name
        Set-NetAdapterAdvancedProperty -Name $n -RegistryKeyword "*InterruptModeration" -RegistryValue 0 -ErrorAction SilentlyContinue
        Set-NetAdapterAdvancedProperty -Name $n -RegistryKeyword "*RSS" -RegistryValue 1 -ErrorAction SilentlyContinue
        Set-NetAdapterAdvancedProperty -Name $n -RegistryKeyword "*FlowControl" -RegistryValue 3 -ErrorAction SilentlyContinue
        Set-NetAdapterAdvancedProperty -Name $n -RegistryKeyword "SpeedDuplex" -RegistryValue 0 -ErrorAction SilentlyContinue  # Auto-negotiate max
        Disable-NetAdapterPowerManagement -Name $n -ErrorAction SilentlyContinue
    }
    ipconfig /flushdns 2>&1 | Out-Null
    Write-Host "[NET-NUCLEAR] Nagle off, RSS on, ECN off, IntMod off, all adapters max, Nagle=0 on all interfaces" -ForegroundColor Green
}

& $__extractedCommandName @__extractedArgs
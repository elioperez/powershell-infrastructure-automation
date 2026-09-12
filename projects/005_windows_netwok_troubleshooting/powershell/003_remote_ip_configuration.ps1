# REMOTE IP CONFIGURATION

# Define the remote Windows targets
$TargetIP = @(
    "192.168.56.125"
    "192.168.56.127"
)

# Request credentials securely
$Credential = Get-Credential

# Connecting to remote endpoint
foreach ($pc in $TargetIP){
    Write-Host "=== Session Established in $pc === " -ForegroundColor Cyan

    $Session = New-PSSession `
        -ComputerName $pc `
        -Credential $Credential
    
    # Collect IP configuration
    Invoke-Command `
        -Session $Session `
        -ScriptBlock {
            Get-NetIPConfiguration | 
                Select-Object `
                    InterfaceAlias,
                    InterfaceIndex,
                    IPv6Address,
                    IPv4DefaultGateway,
                    DNSServer

        }
    
  

    #  Store  ip configuration
    $Report | Format-Table |
    Export-Csv `
    "D:\powershell-infrastructure-automation\projects\005_windows_netwok_troubleshooting\powershell\output\$($pc)_ip_configuration.csv" `
    -NoTypeInformation -Verbose

    $Report | Format-Table |
    Out-File `
    "D:\powershell-infrastructure-automation\projects\005_windows_netwok_troubleshooting\powershell\output\$($pc)_ip_configuration.txt" `
    -Verbose
    
}

# Remove the remote session
Get-PSSession | Remove-PSSession -Verbose

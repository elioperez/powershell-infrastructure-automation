# REMOTE DNS CHECK

# Define the remote Windows target
$TargetIP = @(
    "192.168.56.125"
    "192.168.56.129"
)

# Request credentials securely
$Credential = Get-Credential

# Check DNS remotely
$Result = foreach ($pc in $TargetIP){
    
    $Session = New-PSSession `
        -ComputerName $pc `
        -Credential $Credential

    Write-Host "============= Connecting to $pc ==============" -ForegroundColor Cyan

    Invoke-Command `
        -Session $Session `
        -ScriptBlock {
            
            $DnsConfig = Get-DnsClientServerAddress -AddressFamily IPv4
            $TestName = "www.microsoft.com"



        [PSCustomObject]@{
            ComputerName = $env:COMPUTERNAME
            TestName     = $TestName
            IPAddress    = $DnsConfig.ServerAddresses
        } | Format-Table -AutoSize -Wrap
            
        }
}

# Displaying and Store information
$Result
$Result |
    Format-Table -AutoSize -Wrap |
    Out-File `
    'D:\powershell-infrastructure-automation\projects\005_windows_netwok_troubleshooting\powershell\output\005_remote_dns_test.txt'


# Clean up the remote session
Get-PSSession | Remove-PSSession -Verbose
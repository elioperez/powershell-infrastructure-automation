# REMOTE GATEWAY TEST

# Define the remote Windows target
$TargetIP =  @(
    "192.168.56.125"
    "192.168.56.129"
)

# Request credentials securely
$Credential = Get-Credential

# Check default gateway remotely
 $Result = foreach ($pc in $TargetIP){
    $Session = New-PSSession `
        -ComputerName $pc `
        -Credential $Credential

Write-Host "========= Connecting to $pc ============" -ForegroundColor Cyan

 Invoke-Command `
    -Session $Session `
    -ScriptBlock {
        # Test the configured default gateway
        $Configuration = Get-NetIPConfiguration | 
            Where-Object { $_.IPv4DefaultGateway }        
        
        foreach ($i in $Configuration){
            $Gateway = $i.IPv4DefaultGateway.Nexthop

            $Test = Test-Connection `
                -ComputerName $Gateway `
                -Count 1 `
                -Quiet

            [PSCustomObject]@{
                ComputerName = $env:COMPUTERNAME
                Interface    = $i.InterfaceAlias
                Gateway      = $Gateway
                Reachable    = $Test
            } | Format-Table 
               
          }
        }
} 

# Displaying and Store information
$Result
$Result | 
    Format-Table -AutoSize |
    Out-File `
    "D:\powershell-infrastructure-automation\projects\005_windows_netwok_troubleshooting\powershell\output\004_remote_gateway_test.txt"

# Clean up the remote session
Get-PSSession | Remove-PSSession -Verbose
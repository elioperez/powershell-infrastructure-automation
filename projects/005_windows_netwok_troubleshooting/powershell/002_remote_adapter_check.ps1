# REMOTE ADAPTERS CHECK

# Define the remote Windows targets
$TargetIP = @(
    #"192.168.56.125"
    "192.168.56.127"
)

# Request credentials securely
$Credential = Get-Credential

# Check network adapter state remotely
foreach ($pc in $TargetIP){
    $Session = New-PSSession `
        -ComputerName $pc `
        -Credential $Credential

    Write-Host "=================== $pc ====================" -ForegroundColor Cyan

    Invoke-Command `
        -Session $Session `
        -ScriptBlock {
            Get-NetAdapter | Select-Object  Name,
                                            InterfaceDescription,
                                            Status,MacAddress,
                                            LinkSpeed
        }
}
# Clean up the remote session
Get-PSSession | Remove-PSSession -Verbose
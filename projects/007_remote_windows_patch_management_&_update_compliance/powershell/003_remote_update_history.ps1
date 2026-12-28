## PROJECT 007 
# REMOTE PATCH MANAGEMENT & UPDATE COMPLIANCE --> MONITOR: (Infrastructure Automation)
# 002_remote_hotfix_inventory.ps1


# Define the remote computer.
# Define el equipo remoto.
$targetIP = "192.168.56.125"

# Request remote administrative credentials.
# Solicitar credenciales administrativas remotas.
$Credential = Get-Credential
$Session = $null

# Define the update investigation window.
# Definir la ventana de investigación de actualizaciones.
try {

    # Establish the remote session.
    # Establecer la sesión remota.

    $Session = New-PSSession `
        -ComputerName $targetIP `
        -Credential $Credential `
        -ErrorAction Stop

    $Results = Invoke-Command -Session $Session -ScriptBlock {
        # Collect Windows Update client events.
        # Recopilar eventos del cliente de Windows Update.

        $Events = Get-WinEvent `
            -FilterHashtable @{
                LogName   = 'System'
                StartTime = (Get-Date).AddDays(-30)
                ProviderName = 'Microsoft-Windows-WindowsUpdateClient'
            } `
            -ErrorAction SilentlyContinue

        foreach ($Event in $Events) {

            [PSCustomObject]@{
                ComputerName = $env:COMPUTERNAME
                TimeCreated  = $Event.TimeCreated
                EventID      = $Event.Id
                Provider     = $Event.ProviderName
                Level        = $Event.LevelDisplayName
                Message      = $Event.Message
            }
        }

    } -ArgumentList $StartTime

    $Results | Select-Object  PSComputerName,
                ComputerName ,
                TimeCreated,
                EventID,
                Provider,
                 Level,
                 Message | Export-Csv `
            -Path "D:\powershell-infrastructure-automation\projects\007_remote_windows_patch_management_&_update_compliance\output\update_history.csv" `
            -NoTypeInformation `
            -Encoding UTF8 `
            -delimiter ',' `
            -Append `
            -Force `
            -Verbose

    $Results | Format-Table -AutoSize

}
catch {

    Write-Error "Update history collection failed: $($_.Exception.Message)"
}
finally {

    if ($Session) {
        Write-Host "===== Cleaning up the remote session ====="
        Remove-PSSession $Session -Verbose
    }
}
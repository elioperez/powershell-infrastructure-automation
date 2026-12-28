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

try {

    # Establish PowerShell Remoting.
    # Establecer PowerShell Remoting.

    $Session = New-PSSession `
        -ComputerName $targetIP `
        -Credential $Credential `
        -ErrorAction Stop

    $Results = Invoke-Command -Session $Session -ScriptBlock {

        # Collect installed Windows hotfixes.
        # Recopilar las actualizaciones instaladas de Windows.

        Get-HotFix |
            Sort-Object InstalledOn -Descending |
            Select-Object `
                PSComputerName,
                HotFixID,
                Description,
                InstalledBy,
                InstalledOn
    }

    # Export structured patch evidence.
    # Exportar evidencia estructurada de actualizaciones.

    $Results | Select-Object  PSComputerName,
                HotFixID,
                Description,
                InstalledBy,
                InstalledOn | Export-Csv `
            -Path "D:\powershell-infrastructure-automation\projects\007_remote_windows_patch_management_&_update_compliance\output\hotfix_inventory.csv" `
            -NoTypeInformation `
            -Encoding UTF8 `
            -delimiter ',' `
            -Append `
            -Force `
            -Verbose

    $Results | Format-Table -AutoSize

}
catch {

    Write-Error "Hotfix inventory failed: $($_.Exception.Message)"
}
finally {

    if ($Session) {
        Write-Host "===== Cleaning up the remote session ====="
        Remove-PSSession $Session  -Verbose
    }
}

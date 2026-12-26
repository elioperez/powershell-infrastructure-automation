## SCRIPT 006— REMOTE DEVICE DISK MONITOR: (Infrastructure Automation: checks DISK on a remote Windows computers.)

# Define the remote Windows target.
# Define el equipo Windows remoto.
$targetIP = "192.168.56.125"

# Request credentials securely.
# Solicita las credenciales de forma segura.
$Credential = Get-Credential

# Create the remote PowerShell session.
# Crea la sesión remota de PowerShell.
$Session = New-PSSession -ComputerName $targetIP -Credential $Credential

# Collect DISK utilization remotely.
# Recopila el uso de MEMORY remotamente.
Invoke-Command -Session $Session -ScriptBlock {

# Collect mounted Windows volumes.
# Recopila los volúmenes montados de Windows.

$Volumes = Get-Volume |
    Where-Object DriveLetter

# Evaluate each mounted volume.
# Evalúa cada volumen montado.

foreach ($Volume in $Volumes) {

    # Calculate used space.
    # Calcula el espacio utilizado.
    $UsedSpace = $Volume.Size - $Volume.SizeRemaining

    # Calculate utilization percentage.
    # Calcula el porcentaje de utilización.
    $UsedPercent = if ($Volume.Size -gt 0) {
        ($UsedSpace / $Volume.Size) * 100

    } else {
        0
    }

    $UsedPercent = [math]::Round($UsedPercent, 2)

    # Classify disk utilization.
    # Clasifica la utilización del disco.
    if ($UsedPercent -ge 90) {
        $Status = "Critical"
    } elseif ($UsedPercent -ge 80) {
        $Status = "Warning"
        } else {
            $Status = "Healthy"
        }

    # Return structured volume information.
    # Devuelve información estructurada del volumen.

    [PSCustomObject]@{
        ComputerName = $env:COMPUTERNAME
        Timestamp = Get-Date
        Drive = "$($Volume.DriveLetter):"
        FileSystem = $Volume.FileSystem
        SizeGB = [math]::Round($Volume.Size / 1GB, 2)
        FreeGB = [math]::Round($Volume.SizeRemaining / 1GB,2)
        UsedPercent = $UsedPercent
        DiskStatus = $Status
    }
}
}

# Clean up the remote session.
# Limpia la sesión remota.
    if ($Session) {
        Write-Host "===== Cleaning up the remote session ====="
        Remove-PSSession $Session -Verbose
}

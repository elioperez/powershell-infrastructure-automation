## SCRIPT 004 — REMOTE CPU MONITOR  -->  MONITOR: (Infrastructure Automation: checks CPU on a remote Windows computers.)

# Define the remote Windows target.
# Define el equipo Windows remoto.
$targetIP = "192.168.56.125"

# Request credentials securely.
# Solicita las credenciales de forma segura.
$Credential = Get-Credential

# Create the remote PowerShell session.
# Crea la sesión remota de PowerShell.
$Session = New-PSSession -ComputerName $targetIP -Credential $Credential

# Collect CPU utilization remotely.
# Recopila el uso de CPU remotamente.
Invoke-Command -Session $Session -ScriptBlock {

        # Read total processor utilization.
        # Lee el uso total del procesador.
        $CPU = (Get-Counter '\Processor(_Total)\% Processor Time').CounterSamples.CookedValue

# Round the value for operational reporting.
# Redondea el valor para el reporte operativo.
        $CPU = [math]::Round($CPU, 2)

        # Classify CPU health.
        # Clasifica el estado de salud de la CPU.
        if ($CPU -ge 90) {
            $Status = "CRITICAL"
        }
        elseif ($CPU -ge 75) {
            $Status = "WARNING"
        }
        else {
            $Status = "HEALTHY"
        }
[PSCustomObject]@{
            ComputerName = $env:COMPUTERNAME
            CPUPercent = $CPU
            CPUStatus = $Status
            Timestamp = Get-Date
        }
    }

# Clean up the remote session.
# Limpia la sesión remota.
    if ($Session) {
        Remove-PSSession $Session
    }

# Clean up the remote session.
# Limpia la sesión remota.
    if ($Session) {
        Write-Host "===== Cleaning up the remote session ====="
        Remove-PSSession $Session -Verbose
}

# Clean up the remote session.
# Limpia la sesión remota.
    if ($Session) {
        Write-Host "===== Cleaning up the remote session ====="
        Remove-PSSession $Session -Verbose
}
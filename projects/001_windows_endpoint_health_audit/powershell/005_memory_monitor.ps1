## SCRIPT 005 — REMOTE MEMORY MONITOR  -->  MONITOR: (Infrastructure Automation: checks MEMORY on a remote Windows computers.)

# Define the remote Windows target.
# Define el equipo Windows remoto.
$targetIP = "192.168.56.125"

# Request credentials securely.
# Solicita las credenciales de forma segura.
$Credential = Get-Credential

# Create the remote PowerShell session.
# Crea la sesión remota de PowerShell.
$Session = New-PSSession -ComputerName $targetIP -Credential $Credential

# Collect MEMORY utilization remotely.
# Recopila el uso de MEMORY remotamente.
Invoke-Command -Session $Session -ScriptBlock {

# Collect Windows memory information.
# Recopila información de memoria de Windows.
$OS = Get-CimInstance Win32_OperatingSystem


# Calculate total and available memory in GB.
# Calcula la memoria total y disponible en GB.
$TotalMemoryGB = $OS.TotalVisibleMemorySize / 1MB
$FreeMemoryGB = $OS.FreePhysicalMemory / 1MB


# Calculate used memory.
# Calcula la memoria utilizada.
$UsedMemoryGB = $TotalMemoryGB - $FreeMemoryGB


# Calculate memory utilization percentage.
# Calcula el porcentaje de utilización de memoria.
$MemoryUsage = ($UsedMemoryGB / $TotalMemoryGB) * 100
$MemoryUsage = [math]::Round($MemoryUsage, 2)


# Classify memory utilization.
# Clasifica la utilización de memoria.

if ($MemoryUsage -ge 90) {

    $Status = "Critical"

}
elseif ($MemoryUsage -ge 80) {

    $Status = "Warning"

}
else {

    $Status = "Healthy"
}


# Return structured memory information.
# Devuelve información estructurada de memoria.

[PSCustomObject]@{

    ComputerName = $env:COMPUTERNAME
    Timestamp = Get-Date
    TotalMemoryGB = [math]::Round($TotalMemoryGB, 2)
    UsedMemoryGB = [math]::Round($UsedMemoryGB, 2)
    FreeMemoryGB = [math]::Round($FreeMemoryGB, 2)
    MemoryUsagePercent = $MemoryUsage
    MemoryStatus = $Status
    }
}

# Clean up the remote session.
# Limpia la sesión remota.
    if ($Session) {
        Write-Host "===== Cleaning up the remote session ====="
        Remove-PSSession $Session -Verbose
}

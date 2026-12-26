## 006 PROJECT WINDOWS EVENT LOGS  -->  MONITOR: (Infrastructure Automation)
# 002_remote_system_error_analysis.ps1


# Define the remote Windows target.
# Define el equipo Windows remoto.
$targetIP = "192.168.56.125" 

# Request credentials securely.
# Solicita las credenciales de forma segura.
$Credential = Get-Credential

# Create the remote PowerShell session.
# Crea la sesión remota de PowerShell.
$Session = New-PSSession -ComputerName $targetIP -Credential $Credential

# Analyze System errors remotely.
# Analiza errores del registro System remotamente.
Invoke-Command -Session $Session -ScriptBlock {
# Retrieve recent System events.
# Obtiene eventos recientes del registro System.
        Get-WinEvent `
            -FilterHashtable @{
                LogName = "System"
                Level = 1,2
                StartTime = (Get-Date).AddHours(-24)
            } |

        # Normalize event information.
        # Normaliza la información del evento.
        Select-Object `
            @{Name="ComputerName";
            Expression={$env:COMPUTERNAME}},
            TimeCreated,
            Id,
            LevelDisplayName,
            ProviderName,
            Message
    }

# Clean up the remote session.
# Limpia la sesión remota.
    if ($Session) {
        Write-Host "===== Cleaning up the remote session ====="
        Remove-PSSession $Session -Verbose
}

## 006 PROJECT WINDOWS EVENT LOGS  -->  MONITOR: (Infrastructure Automation)
# 001_remote_event_inventory.ps1


# Define the remote Windows target.
# Define el equipo Windows remoto.
$targetIP = "192.168.56.125" 

# Request credentials securely.
# Solicita las credenciales de forma segura.
$Credential = Get-Credential

# Create the remote PowerShell session.
# Crea la sesión remota de PowerShell.
$Session = New-PSSession -ComputerName $targetIP -Credential $Credential

# Collect recent System events remotely.
# Recopila eventos recientes del registro System remotamente.
Invoke-Command -Session $Session -ScriptBlock {
        # Retrieve the latest System events.
        # Obtiene los eventos más recientes del registro System.
        Get-WinEvent `
            -LogName System `
            -MaxEvents 25 |

        # Select useful event properties.
        # Selecciona propiedades útiles del evento.
        Select-Object `
            TimeCreated,
            Id,
            LevelDisplayName,
            ProviderName,
            LogName,
            MachineName,
            Message
    }

# Clean up the remote session.
# Limpia la sesión remota.
    if ($Session) {
        Write-Host "===== Cleaning up the remote session ====="
        Remove-PSSession $Session -Verbose
}
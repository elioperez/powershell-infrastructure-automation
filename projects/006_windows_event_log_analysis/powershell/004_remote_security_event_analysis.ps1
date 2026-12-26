## 006 PROJECT WINDOWS EVENT LOGS  -->  MONITOR: (Infrastructure Automation)
# 004_remote_security_event_analysis.ps1

# Define the remote Windows target.
# Define el equipo Windows remoto.
$targetIP = "192.168.56.125" 

# Request credentials securely.
# Solicita las credenciales de forma segura.
$Credential = Get-Credential

# Establish a remote session.
# Establece una sesión remota.
$Session = New-PSSession -ComputerName $targetIP -Credential $Credential

# Collect recent Security events.
# Recopila eventos recientes del registro Security.
Invoke-Command -Session $Session -ScriptBlock {
        # Retrieve recent Security events.
        # Obtiene eventos recientes del registro Security.
        Get-WinEvent `
            -FilterHashtable @{
                LogName = "Security"
                StartTime = (Get-Date).AddHours(-24)
            } `
            -MaxEvents 100 |

        # Normalize event data.
        # Normaliza los datos de eventos.
        Select-Object `
            @{Name="ComputerName";Expression={$env:COMPUTERNAME}},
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
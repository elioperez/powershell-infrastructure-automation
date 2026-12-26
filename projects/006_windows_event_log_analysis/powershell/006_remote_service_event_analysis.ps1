## 006 PROJECT WINDOWS EVENT LOGS  -->  MONITOR: (Infrastructure Automation)
# 006_remote_service_event_analysis.ps1

# Define the remote target.
# Define el objetivo remoto.
$targetIP = "192.168.56.125"

# Request credentials.
# Solicita credenciales.
$Credential = Get-Credential

# Initialize the remote session variable.
$Session = $null
try {
# Create the remote session.
# Crea la sesión remota.
    $Session = New-PSSession `
        -ComputerName $targetIP `
        -Credential $Credential


    # Search for Service Control Manager events.
    # Busca eventos relacionados con Service Control Manager.
    Invoke-Command -Session $Session -ScriptBlock {

        # Query recent System events.
        # Consulta eventos recientes del registro System.
        Get-WinEvent `
            -FilterHashtable @{
                LogName = "System"
                ProviderName = "Service Control Manager"
                StartTime = (Get-Date).AddHours(-24)
            } |

        # Return normalized service event information.
        # Devuelve información normalizada de eventos de servicios.
        Select-Object `
            @{Name="ComputerName";Expression={$env:COMPUTERNAME}},
            TimeCreated,
            Id,
            LevelDisplayName,
            ProviderName,
            Message
    }
}
catch {

    # Report service event analysis failure.
    # Reporta el fallo del análisis de eventos de servicios.
    Write-Error "Service event analysis failed: $($_.Exception.Message)"
}
finally {

    # Remove the remote session.
    # Elimina la sesión remota.
    if ($Session) {
        Write-Host "===== Cleaning up the remote session ====="
        Remove-PSSession $Session
    }
}

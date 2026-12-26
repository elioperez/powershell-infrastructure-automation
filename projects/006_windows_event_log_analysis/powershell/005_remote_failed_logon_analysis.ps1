## 006 PROJECT WINDOWS EVENT LOGS  -->  MONITOR: (Infrastructure Automation)
# 005_remote_failed_logon_analysis.ps1

# Define the remote Windows target.
# Define el equipo Windows remoto.
$targetIP = "192.168.56.125" 

# Request credentials securely.
# Solicita las credenciales de forma segura.
$Credential = Get-Credential

# Initialize remote session.
$Session = $null
try {

    # Establish a remote session.
    # Establece una sesión remota.
    $Session = New-PSSession -ComputerName $targetIP -Credential $Credential

    # Search for failed logon events.
    # Busca eventos de inicio de sesión fallidos.
    Invoke-Command -Session $Session -ScriptBlock {

        # Query Security event ID 4625.
        # Consulta el evento 4625 del registro Security.
        Get-WinEvent `
            -FilterHashtable @{
                LogName = "Security"
                Id = 4625
                StartTime = (Get-Date).AddHours(-24)
            } |

        # Return normalized event information.
        # Devuelve información normalizada del evento.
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

    # Report failed-logon analysis errors.
    # Reporta errores del análisis de inicios de sesión fallidos.
    Write-Error "Failed logon analysis failed: $($_.Exception.Message)"
}
finally {

    # Remove the remote session.
    # Elimina la sesión remota.
    if ($Session) {
        Write-Host "===== Cleaning up the remote session ====="
        Remove-PSSession $Session -Verbose
    }
}


###
# Important:
# A 4625 event is an indicator that a failed logon occurred.
# It is not automatically proof of an attack.
###
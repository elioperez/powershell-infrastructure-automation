## 006 PROJECT WINDOWS EVENT LOGS  -->  MONITOR: (Infrastructure Automation)
# 007_remote_critical_event_analysis.ps1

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


    # Search recent critical events.
    # Busca eventos críticos recientes.
    Invoke-Command -Session $Session -ScriptBlock {

        # Search across important Windows logs.
        # Busca en registros importantes de Windows.
        foreach ($Log in @("System", "Application")) {

            Get-WinEvent `
                -FilterHashtable @{
                    LogName = $Log
                    Level = 1
                    #StartTime = (Get-Date).AddHours(-24)
                } |

            Select-Object `
                @{Name="ComputerName";Expression={$env:COMPUTERNAME}},
                TimeCreated,
                Id,
                LevelDisplayName,
                ProviderName,
                LogName,
                Message
        }
    }
}
catch {

    # Report critical event analysis failure.
    # Reporta el fallo del análisis de eventos críticos.
    Write-Error "Critical event analysis failed: $($_.Exception.Message)"
}
finally {

    # Remove the remote session.
    # Elimina la sesión remota.
    if ($Session) {
        Write-Host "===== Cleaning up the remote session ====="
        Remove-PSSession $Session -Verbose
    }
}

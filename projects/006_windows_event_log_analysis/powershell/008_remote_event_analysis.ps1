## 006 PROJECT WINDOWS EVENT LOGS  -->  MONITOR: (Infrastructure Automation)
# 008_remote_event_analysis.ps1


# Define the remote computer.
# Define el equipo remoto.
$targetIP = "192.168.56.125"

# Request credentials securely.
# Solicita las credenciales de forma segura.
$Credential = Get-Credential

# Initialize the remote session variable.
# Inicializa la variable de la sesión remota.
$Session = $null

try {

    # 1. Connect to the remote computer.
    # 1. Conectarse al equipo remoto.
    $Session = New-PSSession `
        -ComputerName $targetIP `
        -Credential $Credential `
        -ErrorAction Stop

    # 2. Collect Windows events from the remote computer.
    # 2. Recopilar eventos de Windows del equipo remoto.
    $Results = Invoke-Command -Session $Session -ScriptBlock {

        # Calculate the beginning of the last 24 hours.
        # Calcular el inicio de las últimas 24 horas.
        $StartTime = (Get-Date).AddHours(-24)

        # Define the event logs.
        # Definir los registros de eventos.
        $Logs = @("System", "Application", "Security")

        # Process each event log.
        # Procesar cada registro de eventos.
        foreach ($Log in $Logs) {

            # Collect Critical, Error, and Warning events.
            # Recopilar eventos Critical, Error y Warning.
            Get-WinEvent -FilterHashtable @{
                LogName = $Log
                Level = 1, 2, 3
                StartTime = $StartTime
            } -ErrorAction SilentlyContinue |

            # Select the information required for the report.
            # Seleccionar la información necesaria para el reporte.
            Select-Object @{
                Name = "ComputerName"
                Expression = { $env:COMPUTERNAME }
            },
            LogName,
            TimeCreated,
            Id,
            LevelDisplayName,
            ProviderName,
            Message
        }
    }

    # 3. Export the collected events to a CSV report.
    # 3. Exportar los eventos recopilados a un reporte CSV.
    $Results | Select-Object LogName, TimeCreated, Id, LevelDisplayName, ProviderName, Message |
        Export-Csv ".\008_remote_event_report.csv" `
            -NoTypeInformation `
            -Encoding UTF8 `
            -delimiter ',' `
            -Append `
            -Force `
            -Verbose


    # Confirm report creation.
    # Confirmar la creación del reporte.
    Write-Host "CSV report created successfully."

}

catch {

    Write-Host "An error occurred: $($_.Exception.Message)"
}
finally {

    # 4. Close the remote session.
    # 4. Cerrar la sesión remota.
    if ($null -ne $Session) {
        Write-Host "===== Cleaning up the remote session ====="
        Remove-PSSession -Session $Session -Verbose
    }
}

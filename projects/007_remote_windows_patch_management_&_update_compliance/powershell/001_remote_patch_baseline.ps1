## PROJECT 007 
# REMOTE PATCH MANAGEMENT & UPDATE COMPLIANCE --> MONITOR: (Infrastructure Automation)
# 001_remote_patch_baseline.ps1


# Define the remote computer.
# Define el equipo remoto.
$targetIP = "192.168.56.125"

# Request credentials securely for the remote endpoint.
# Solicitar credenciales de forma segura para el equipo remoto.
$Credential = Get-Credential

# Initialize the remote session variable.
# Inicializa la variable de la sesión remota.
$Session = $null

# Request credentials securely for the remote endpoint.
# Solicitar credenciales de forma segura para el equipo remoto.
$Credential = Get-Credential

# Initialize the remote session variable.
# Inicializar la variable de la sesión remota.
$Session = $null

try {

    # 1. Create the remote PowerShell session.
    # 1. Crear la sesión remota de PowerShell.
    $Session = New-PSSession `
        -ComputerName $targetIP `
        -Credential $Credential `
        -ErrorAction Stop

    # 2. Collect the Windows patch baseline remotely.
    # 2. Recopilar remotamente la línea base de actualizaciones de Windows.
    $Result = Invoke-Command -Session $Session -ScriptBlock {

        # Retrieve operating system information.
        # Obtener información del sistema operativo.
        $OS = Get-CimInstance Win32_OperatingSystem

        # Retrieve the Windows Update service status.
        # Obtener el estado del servicio Windows Update.
        $UpdateService = Get-Service `
            -Name wuauserv `
            -ErrorAction SilentlyContinue

        # Count installed Windows hotfixes.
        # Contar las actualizaciones instaladas de Windows.
        $HotfixCount = @(
            Get-HotFix -ErrorAction SilentlyContinue
        ).Count

        # Create a structured baseline report.
        # Crear un reporte estructurado de la línea base.
        [PSCustomObject]@{
            ComputerName       = $env:COMPUTERNAME
            OperatingSystem    = $OS.Caption
            OSVersion          = $OS.Version
            LastBoot           = $OS.LastBootUpTime
            WindowsUpdateState = $UpdateService.Status
            InstalledHotfixes  = $HotfixCount
            Timestamp          = Get-Date
        }
    }

    # 3. Display the remote patch baseline.
    # 3. Mostrar la línea base de actualizaciones remota.
    $Result | Format-List

}

catch {

    # Report errors during the patch baseline operation.
    # Informar errores durante la operación de línea base.
    Write-Error "Patch baseline failed: $($_.Exception.Message)"
}

finally {

    # 4. Always close the remote session.
    # 4. Siempre cerrar la sesión remota.
    if ($Session) {
        Write-Host "===== Cleaning up the remote session ====="
        Remove-PSSession $Session -Verbose
    }
}

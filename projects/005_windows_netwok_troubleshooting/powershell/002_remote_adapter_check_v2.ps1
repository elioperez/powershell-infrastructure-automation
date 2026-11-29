# Define the remote Windows targets.
# Define el equipo Windows remotos.
$targetIP = Get-Content 'c:\computers.txt'

# Request credentials securely.
# Solicita las credenciales de forma segura.
$credential = Get-Credential

# Establish the remote PowerShell session.
# Establece la sesión remota de PowerShell.
$session = New-PSSession `
-ComputerName $targetIP `
-Credential $credential

# Check network adapter state remotely.
# Comprueba remotamente el estado de los adaptadores de red.
$result = Invoke-Command `
-Session $session `
-ScriptBlock {
    $adapter = Get-NetAdapter -Physical
    [pscustomobject]@{
    ComputerName = $env:COMPUTERNAME
    Interfaces = $adapter.Name -join " / "
    Status = $adapter.Status -join " / "
    MacAddress = $adapter.MacAddress -join " / "
    LinkSpeed = $adapter.LinkSpeed -join " "

    }
}

# Display adapter information.
# Muestra la información de los adaptadores.
$result | Format-Table -AutoSize

# Clean up the remote session.
# Limpia la sesión remota.
if ($Session) {
    Remove-PSSession $Session
}

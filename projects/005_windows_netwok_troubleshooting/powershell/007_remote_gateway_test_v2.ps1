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

# Test the configured default gateway.
# Prueba la puerta de enlace predeterminada configurada.
$result = Invoke-Command `
-Session $session `
-ScriptBlock {
    $Config = Get-NetAdapter -Physical | Get-NetIPConfiguration
    $gw = $Config.IPv4DefaultGateway.NextHop
    $test = Test-Connection $gw -Count 2 -Quiet

[pscustomobject]@{
    ComputerName = $env:COMPUTERNAME
    Gateway = $gw
    Test = $test
    Status       = if ($Test) { "PASS" } else { "FAIL" }
    }

}

$result | Format-Table -AutoSize

# Clean up the remote session.
# Limpia la sesión remota.
if ($Session) {
    Remove-PSSession $Session
}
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

# Check Network IP Congiguration.
# Chequear el direccionamiento IP.
$result = Invoke-Command `
-Session $session `
-ScriptBlock {
    $interface = Get-NetAdapter -Physical | Get-NetIPInterface -AddressFamily IPv4
    $ipConfig = Get-NetAdapter -Physical | Get-NetIPConfiguration

    [PSCustomObject]@{
        ComputerName = $env:COMPUTERNAME
        Interfaces = $interface.interfaceAlias -join ' '
        Dhcp = $interface.dhcp -join ' '
        IPv4 = $ipconfig.IPv4Address.IPAddress -join ' '
        SubNet = $ipconfig.IPv4Address.PrefixLength -join ' '
        Gateway = $ipconfig.IPv4DefaultGateway.NextHop
        DNSserver = $ipconfig.DNSServer.ServerAddresses -join ' '
    }

} 

$result | Format-Table -AutoSize

# Clean up the remote session.
# Limpia la sesión remota.
if ($Session) {
    Remove-PSSession $Session
}
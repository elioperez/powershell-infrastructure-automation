# 1. CONFIGURATION

$targetIP = Get-Content C:\computers.txt


# 2. FUNCTIONS

function Check-Gateway {

    $gateway = (Get-NetIPConfiguration).IPv4DefaultGateway.NextHop

    return $gateway
}


function New-Report {

    param(
        $Target,
        $Gateway
    )

    Write-Host "REPORT FOR $Target"
    Write-Host "Gateway: $Gateway"

}


function Main {

    $gateway = Check-Gateway

    New-Report -Target $targetIP -Gateway $gateway

}


# 3. EXECUTION

Main
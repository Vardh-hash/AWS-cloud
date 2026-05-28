# Connect to vCenter
Connect-VIServer -Server vcenter.domain.com

# Target cluster
$cluster = Get-Cluster "Prod-Cluster"

# Desired ESXi version
$baseline = "ESXi-8.0U3j"

# Get hosts
$hosts = Get-Cluster $cluster | Get-VMHost

foreach ($host in $hosts) {

    $version = $host.Version

    if ($version -ne "8.0.3") {

        Write-Host "Patching host: $($host.Name)"

        # Enter maintenance mode
        Set-VMHost -VMHost $host -State Maintenance -Evacuate

        # Apply patch using Lifecycle Manager
        Remediate-Inventory -Entity $host -Baseline $baseline

        # Wait for reboot
        Start-Sleep -Seconds 300

        # Exit maintenance mode
        Set-VMHost -VMHost $host -State Connected

        Write-Host "Completed: $($host.Name)"
    }
}

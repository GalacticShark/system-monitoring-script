# PowerShell System Monitor Script
$LOGFILE = "system_monitor.log"

# Timestamp
Add-Content -Path $LOGFILE -Value "----- $(Get-Date) -----"

# Disk Usage
Add-Content -Path $LOGFILE -Value "Disk Usage:"
Get-WmiObject -Class Win32_LogicalDisk | Select-Object DeviceID, @{Name="Size(GB)";Expression={[math]::Round($_.Size/1GB,2)}}, @{Name="FreeSpace(GB)";Expression={[math]::Round($_.FreeSpace/1GB,2)}}, @{Name="Used%";Expression={[math]::Round((($_.Size-$_.FreeSpace)/$_.Size)*100,2)}} | Format-Table -AutoSize | Out-String | Add-Content -Path $LOGFILE
Add-Content -Path $LOGFILE -Value ""

# CPU Usage
Add-Content -Path $LOGFILE -Value "CPU Usage:"
$cpu = Get-WmiObject -Class Win32_Processor | Select-Object -ExpandProperty LoadPercentage
Add-Content -Path $LOGFILE -Value "$cpu%"

# CPU Alert
if ($cpu -ge 80) {
    Add-Content -Path $LOGFILE -Value "WARNING: High CPU usage detected ($cpu%)"
}
Add-Content -Path $LOGFILE -Value ""

# Memory Usage
Add-Content -Path $LOGFILE -Value "Memory Usage:"
$os = Get-WmiObject -Class Win32_OperatingSystem
$totalMem = [math]::Round($os.TotalVisibleMemorySize/1KB,2)
$freeMem = [math]::Round($os.FreePhysicalMemory/1KB,2)
$usedMem = $totalMem - $freeMem
$memPercent = [math]::Round(($usedMem/$totalMem)*100,2)
Add-Content -Path $LOGFILE -Value "Used: $usedMem GB / Total: $totalMem GB ($memPercent%)"

# Memory Alert
if ($memPercent -ge 80) {
    Add-Content -Path $LOGFILE -Value "WARNING: High memory usage detected ($memPercent%)"
}
Add-Content -Path $LOGFILE -Value ""

# Top Processes by CPU
Add-Content -Path $LOGFILE -Value "Top 10 Processes by CPU Usage:"
Get-Process | Sort-Object CPU -Descending | Select-Object -First 10 Name, CPU, WorkingSet | Format-Table -AutoSize | Out-String | Add-Content -Path $LOGFILE
Add-Content -Path $LOGFILE -Value ""

# Running Services
Add-Content -Path $LOGFILE -Value "Running Services:"
Get-Service | Where-Object {$_.Status -eq "Running"} | Select-Object Name, StartType | Format-Table -AutoSize | Out-String | Add-Content -Path $LOGFILE
Add-Content -Path $LOGFILE -Value ""

# Network Test
Add-Content -Path $LOGFILE -Value "Network Status (ping 8.8.8.8):"
$ping = Test-Connection -ComputerName 8.8.8.8 -Count 1 -Quiet
if ($ping) {
    Add-Content -Path $LOGFILE -Value "Network connectivity: OK"
} else {
    Add-Content -Path $LOGFILE -Value "WARNING: Network connectivity issue detected!"
}
Add-Content -Path $LOGFILE -Value ""

Write-Host "Monitoring data logged to $LOGFILE"

# Create sample output
if (!(Test-Path "sample-output")) { New-Item -ItemType Directory -Name "sample-output" }
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
Copy-Item $LOGFILE "sample-output/system_monitor_$timestamp.log"
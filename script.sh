#!/bin/bash
# Log file
LOGFILE="system_monitor.log"
echo "----- $(date) -----" >> "$LOGFILE"

# ------------------
# Disk Usage & Percentage
echo "Disk Usage:" >> "$LOGFILE"
df -h >> "$LOGFILE"
echo "" >> "$LOGFILE"

echo "Disk Usage Percentages:" >> "$LOGFILE"
df -h | awk 'NR>1 {print $1 " - Used: " $5}' >> "$LOGFILE"
echo "" >> "$LOGFILE"

# Alert for disk > 80%
DISK_ALERT=$(df -h | awk 'NR>1 && substr($5,1,length($5)-1) > 80 {print $1 " - " $5 " used"}')
if [ "$DISK_ALERT" ]; then
  echo "WARNING: High disk usage detected!" >> "$LOGFILE"
  echo "$DISK_ALERT" >> "$LOGFILE"
fi
echo "" >> "$LOGFILE"

# ------------------
# CPU Usage & Alert
echo "CPU Usage:" >> "$LOGFILE"
CPU_LOAD=$(wmic cpu get loadpercentage | grep -Eo '[0-9]+')
echo "$CPU_LOAD%" >> "$LOGFILE"
if [ "$CPU_LOAD" -ge 80 ]; then
  echo "WARNING: High CPU usage detected ($CPU_LOAD%)" >> "$LOGFILE"
fi
echo "" >> "$LOGFILE"

# ------------------
# Memory Usage & Percent
echo "Memory Usage:" >> "$LOGFILE"
TOTAL_MEM=$(wmic OS get TotalVisibleMemorySize | grep -Eo '[0-9]+')
FREE_MEM=$(wmic OS get FreePhysicalMemory | grep -Eo '[0-9]+')
USED_MEM=$((TOTAL_MEM - FREE_MEM))
MEM_PERCENT=$((USED_MEM * 100 / TOTAL_MEM))
echo "Used: $USED_MEM KB / Total: $TOTAL_MEM KB ($MEM_PERCENT%)" >> "$LOGFILE"

# Memory alert
if [ "$MEM_PERCENT" -ge 80 ]; then
  echo "WARNING: High memory usage detected ($MEM_PERCENT%)" >> "$LOGFILE"
fi
echo "" >> "$LOGFILE"

# ------------------
# Running Services
echo "Running Services:" >> "$LOGFILE"
wmic service where "state='running'" get name, startmode >> "$LOGFILE"
echo "" >> "$LOGFILE"

# ------------------
# Process Monitoring
echo "Top Processes by Memory Usage:" >> "$LOGFILE"
wmic process get name,processid,workingsetsize | head -15 >> "$LOGFILE"
echo "" >> "$LOGFILE"

# ------------------
# Network Status
echo "Network Status (ping 8.8.8.8):" >> "$LOGFILE"
if ! ping -n 1 8.8.8.8 >> "$LOGFILE" 2>&1; then
  echo "WARNING: Network connectivity issue detected!" >> "$LOGFILE"
fi
echo "" >> "$LOGFILE"

# ------------------
# System Uptime
echo "System Uptime:" >> "$LOGFILE"
wmic os get lastbootuptime >> "$LOGFILE"
echo "" >> "$LOGFILE"

# ------------------
# Log complete
echo "Monitoring data logged to $LOGFILE"

# Copy log to sample-output with timestamp
mkdir -p sample-output
cp "$LOGFILE" "sample-output/system_monitor_$(date +%Y%m%d_%H%M%S).log"

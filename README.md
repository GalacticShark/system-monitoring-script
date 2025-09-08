Overview

This project is a system monitoring script that checks system resources and logs the results.
It has two versions:

Git Bash (Bash) version – compatible with Git Bash on Windows.

PowerShell version – fully functional on Windows PowerShell, including “Top 10 Processes” monitoring.

The scripts monitor and log:

Disk usage (with percentages and alerts)

CPU usage (with alerts)

Memory usage (with percentages and alerts)

Running services

Network connectivity

Top processes by CPU/Memory (PowerShell version only)

Logs are saved with timestamps in a sample-output/ folder for easy tracking.

Notes:

Top 10 Processes works reliably only in the PowerShell version due to Windows command limitations in Git Bash.

Some commands may require administrator privileges.

Git Bash version may skip process monitoring or approximate CPU usage due to WMI limitations.

Setup & Usage
Clone the repository
git clone git@github.com:your-username/system-monitoring-script.git
cd system-monitoring-script

Git Bash Version
# Make script executable
chmod +x script.sh

# Run the script
./script.sh

# View the log
cat system_monitor.log

PowerShell Version
# Run the script
.\script.ps1

# View the log
Get-Content system_monitor.log

Output

Logs are stored in the project folder as system_monitor.log.

A timestamped copy is saved automatically in sample-output/ for historical tracking.

Requirements

Windows (tested on Windows 10/11)

Git Bash or PowerShell

Some commands may require admin privileges
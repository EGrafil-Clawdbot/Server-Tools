# Server Tools 🛠️

A collection of shell scripts for common Linux server maintenance tasks.

## Scripts

| Script | Description |
|---|---|
| `clear-logs.sh` | Clears old system and application logs |
| `update-packages.sh` | Updates all installed packages (apt / yum / dnf) |
| `disk-cleanup.sh` | Removes temp files, old kernels, and apt cache |
| `service-health.sh` | Checks the status of common system services |
| `user-audit.sh` | Lists users with login shells and recent logins |
| `backup-configs.sh` | Backs up key config files to a timestamped archive |
| `rotate-logs.sh` | Manually triggers logrotate for all log definitions |
| `netstat-summary.sh` | Shows listening ports and active connections |
| `memory-check.sh` | Reports memory/swap usage and top consumers |
| `cron-audit.sh` | Lists all cron jobs across all users |

## Usage

```bash
# Make scripts executable
chmod +x *.sh

# Run any script
sudo ./clear-logs.sh
```

> **Note:** Most scripts require root or sudo privileges to run properly.

## Platform Support

Scripts are written for Debian/Ubuntu (apt) with fallback detection for RHEL/CentOS/Fedora (yum/dnf) and Arch (pacman) where applicable.

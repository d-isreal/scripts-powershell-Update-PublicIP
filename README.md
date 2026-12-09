# Update-PublicIP

A Windows PowerShell script that looks up your machine's public IPv4 address and writes it to a file on one or more remote Linux/Unix servers over SSH.

It is useful when a server needs to know your current home or office IP, for example for firewall allow-lists, fail2ban ignore lists, or access rules on a dynamic IP connection.

## How it works

1. Gets your public IPv4 address from [ipify](https://www.ipify.org/) (`https://api4.ipify.org`).
2. Checks that the response really is an IPv4 address.
3. Builds a file with your IP on the first line and any extra IPs you set, one per line, with Unix (LF) line endings.
4. Sends the file to each server over SSH (`cat > /path/to/file`).

If one server fails, the script still tries the rest. It then exits with code `1`.

## Requirements

* Windows PowerShell 5.1 or PowerShell 7+
* OpenSSH client (`ssh`), included with Windows 10/11
* Key-based SSH login to each server (no password prompt), so the script can run unattended
* Write access to the remote file path for the SSH user

## Configuration

Edit the settings block at the top of `Update-PublicIP.ps1`:

```powershell
$Targets = @(
    @{ SshTarget = 'user@your.server.com';       RemoteFile = '/root/myip.txt' }
    @{ SshTarget = 'user@your.secondserver.com'; RemoteFile = '/root/myip.txt' }
)

$ExtraIPs    = @('1.0.0.0', '1.1.1.1', '192.0.2.1', '192.0.2.2')  # or @() for none
$IpLookupUrl = 'https://api4.ipify.org'
```

|Setting|Description|
|-|-|
|`$Targets`|One entry per server: the SSH destination (`user@hostname`) and the remote file to write.|
|`$ExtraIPs`|Extra IPs written after your public IP. Use `@()` for none.|
|`$IpLookupUrl`|Service that returns your public IPv4 address as plain text.|

## Usage

```powershell
powershell -ExecutionPolicy Bypass -File .\\Update-PublicIP.ps1
```

Example output:

```
Public IP: 203.0.113.45
Updated user@your.server.com:/root/myip.txt
```

The remote file then contains:

```
203.0.113.45
1.0.0.0
1.1.1.1
192.0.2.1
192.0.2.2
```

### Run on a schedule

To keep the IP up to date, run the script with Windows Task Scheduler:

```powershell
$action  = New-ScheduledTaskAction -Execute 'powershell.exe' `
           -Argument '-NoProfile -ExecutionPolicy Bypass -File "C:\\Scripts\\Update-PublicIP.ps1"'
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 30)
Register-ScheduledTask -TaskName 'Update Public IP' -Action $action -Trigger $trigger
```

The task must run as the user whose SSH keys are set up.

## Exit codes

|Code|Meaning|
|-|-|
|`0`|All servers updated|
|`1`|One or more servers failed, or the IP lookup failed|

## License

Copyright (C) 2026 Isreal Consulting, LLC.

Licensed under the [GNU Affero General Public License v3.0 or later](https://www.gnu.org/licenses/agpl-3.0.html). See the license header in the script.

## Contact

Isreal Consulting, LLC: https://www.icllc.cc/contact


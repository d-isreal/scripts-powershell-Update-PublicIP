# A Windows PowerShell script to get the public IP address and write it to a file
# on one or more remote servers.
# Copyright (C) 2026 Isreal Consulting, LLC.  All rights reserved.
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published
# by the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.
#
# Contact us: Isreal Consulting, LLC - https://www.icllc.cc/contact

# ======================= CONFIGURATION =======================
# Each target is an SSH destination (user@hostname) and the remote file to write.
$Targets = @(
    @{ SshTarget = 'user@your.server.com';       RemoteFile = '/root/myip.txt' }
    # @{ SshTarget = 'user@your.secondserver.com'; RemoteFile = '/root/myip.txt' }
)

# Extra IPs written after the current public IP (one per line). Use @() for none.
$ExtraIPs = @('1.0.0.0', '1.1.1.1', '192.0.2.1', '192.0.2.2')

# Service that returns your public IPv4 address (api4 forces IPv4)
$IpLookupUrl = 'https://api4.ipify.org'
# =============================================================

$ErrorActionPreference = 'Stop'

# Get the public IP and check that it really is an IPv4 address
$ip = (Invoke-RestMethod -Uri $IpLookupUrl).Trim()
if ($ip -notmatch '^(?:\d{1,3}\.){3}\d{1,3}$') {
    throw "Unexpected response from ${IpLookupUrl}: $ip"
}
Write-Output "Public IP: $ip"

# Join with LF so the file has Unix line endings
$content = (@($ip) + $ExtraIPs) -join "`n"

$failed = 0
foreach ($t in $Targets) {
    try {
        $content | ssh $t.SshTarget "cat > '$($t.RemoteFile)'"
        if ($LASTEXITCODE -ne 0) { throw "ssh exited with code $LASTEXITCODE" }
        Write-Output "Updated $($t.SshTarget):$($t.RemoteFile)"
    }
    catch {
        Write-Warning "Failed to update $($t.SshTarget): $_"
        $failed++
    }
}

if ($failed -gt 0) { exit 1 }

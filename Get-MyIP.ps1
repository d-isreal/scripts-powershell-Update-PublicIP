# A Windows PowerShell script to get the public IP address and write it to a file
# on a remote server.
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


$ErrorActionPreference = 'Stop'

# api4 forces an IPv4 answer, even if your machine also has IPv6
$ip = (Invoke-RestMethod -Uri 'https://api4.ipify.org').Trim()

# Sanity check that it really is an IPv4 address
if ($ip -notmatch '^(?:\d{1,3}\.){3}\d{1,3}$') {
    throw "Unexpected response: $ip"
}

Write-Output $ip

$lines = @($ip, '1.0.0.0', '1.1.1.1', '192.0.2.1', '192.0.2.2')
$lines -join "`n" | ssh user@your.server.com "cat > /root/myip.txt"

$lines2 = @($ip, '1.0.0.0', '1.1.1.1', '192.0.2.1', '192.0.2.2')
$lines2 -join "`n" | ssh user@your.server.com "cat > /root/myip.txt"
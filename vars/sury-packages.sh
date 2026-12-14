#!/usr/bin/env bash
# Ansible managed

# Copyright 2018-2026 Chris Croome
#
# This file is part of the Webarchitects Apache Ansible role.
#
# The Webarchitects Apache Ansible role is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
#
# The Webarchitects Apache Ansible role is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License along with the Webarchitects Apache Ansible role. If not, see <https://www.gnu.org/licenses/>

set -euo pipefail

# distros=(bookworm trixie forky)
distros=(bookworm noble resolute trixie)

# Apache packages from packages.sury.org
echo "apache_pkgs_sury:"
for distro in "${distros[@]}"; do
  # shellcheck disable=SC2016 disable=SC2086
  packages="$(wget -q https://packages.sury.org/apache2/dists/${distro}/main/binary-amd64/Packages.gz -O - | gunzip - | grep -e '^Package' | grep -ve '-dbgsym$' -e '-dbg$' -e '-dev$' -e '^Package-Type' | sed 's/^Package: /      - /' | sort )"
  echo "  - name: ${distro}"
  echo "    pkg:"
  echo "${packages}"
done
echo "..."

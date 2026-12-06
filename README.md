# Webarchitect Apache Ansible Role

[![pipeline status](https://git.coop/webarch/apache/badges/master/pipeline.svg)](https://git.coop/webarch/apache/-/commits/master)

This repo contains an Ansible role for installing and configuring Apache on Debian servers.

If you use this role please use a tagged release, see [the release notes](https://git.coop/webarch/apache/-/releases).

By default this role uses the latest Apache from the [Sury apache2 deb repo](https://packages.sury.org/apache2/README.txt) and [mod_md](https://httpd.apache.org/docs/2.4/mod/mod_md.html) for HTTPS certifiates, optionally the cert and key matching the `inventory_hostname` are be copied for use by other applications, specifically Exim, see the `apache_md_cert_copy` list of dictionaries.

## Usage

Run this role using the `apache_install` tag for the intial install, once `apache2` has been installed the role can be run in check mode.

## Role variables

See the [defaults/main.yml](defaults/main.yml) file for the default variables, the [vars/main.yml](vars/main.yml) file for the preset variables and the [meta/argument_specs.yml](meta/argument_specs.yml) file for the variable specification.

## Server-Side TLS

The [former Mozilla guide](https://wiki.mozilla.org/Security/Server_Side_TLS) has been migrated to [tlsref.org](https://docs.tlsref.org/).

### Debian Trixie

Using the `6.0` guidelines in December 2026 on Debian Trixie with [OpenSSL 3.5.9](https://packages.debian.org/trixie/openssl) and the [latest Apache from Sury](https://httpd.apache.org/download.cgi) currently `2.4.71`, the [modern config](https://configurator.tlsref.org/#server=apache&amp;version=2.4.71&amp;config=modern&amp;openssl=3.5.9&amp;hsts&amp;guideline=6.0) is:

```yaml
apache_md_private_keys:
  - rsa4096
  - secp384r1
apache_ssl_cipher_suites:
  - TLSv1.3 TLS_AES_128_GCM_SHA256:TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256
apache_ssl_conf_cmds:
  - Curves X25519MLKEM768:X25519:prime256v1:secp384r1
apache_ssl_protocol: -all +TLSv1.3
```

The [intermediate config](https://configurator.tlsref.org/#server=apache&amp;version=2.4.71&amp;config=intermediate&amp;openssl=3.5.9&amp;hsts&amp;guideline=6.0) is the same as above with the addition of TLS 1.2 and associated ciphers:

```yaml
apache_ssl_cipher_suites:
  - ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305
  - TLSv1.3 TLS_AES_128_GCM_SHA256:TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256
apache_ssl_protocol: -all +TLSv1.2 +TLSv1.3
```

### Debian Bookworm

Using the `6.0` guidelines in December 2026 on Debian Bookworm with [OpenSSL 3.0.22](https://packages.debian.org/bookworm/openssl) and the [latest Apache from Sury](https://httpd.apache.org/download.cgi) currently `2.4.71`, the [modern config](https://configurator.tlsref.org/#server=apache&amp;version=2.4.71&amp;config=modern&amp;openssl=3.0.22&amp;hsts&amp;guideline=6.0) is:

```yaml
apache_md_private_keys:
  - rsa4096
  - secp384r1
apache_ssl_cipher_suites:
  - TLSv1.3 TLS_AES_128_GCM_SHA256:TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256
apache_ssl_conf_cmds:
  - Curves X25519:prime256v1:secp384r1
apache_ssl_protocol: -all +TLSv1.3
```

The [ntermediate config](https://configurator.tlsref.org/#server=apache&amp;version=2.4.71&amp;config=intermediate&amp;openssl=3.0.22&amp;hsts&amp;guideline=6.0) is the same as above with the addition of TLS 1.2 and the associated ciphers:

```yaml
apache_ssl_protocol: -all +TLSv1.2 +TLSv1.3
apache_ssl_cipher_suites:
  - ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305
  - TLSv1.3 TLS_AES_128_GCM_SHA256:TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256
```

## Systemd hardening

The [Linux Audit Apache hardening profile](https://linux-audit.com/systemd/hardening-profiles/apache/) has been mostly implemented via including the [systemd role](https://git.coop/webarch/systemd) with the following [default](default/main.yml) config:

```yaml
apache_systemd_units:
  - name: apache2
    files:
      - path: /etc/systemd/system/apache2.service.d/apache.conf
        state: templated
        conf:
          Service:
            RemoveIPC: 1
            DevicePolicy: closed
            KeyringMode: private
            LockPersonality: 1
            MemoryDenyWriteExecute: 1
            PrivateDevices: 1
            ProtectClock: 1
            ProtectControlGroups: 1
            ProtectHome: tmpfs
            ProtectHostname: 1
            ProtectKernelLogs: 1
            ProtectKernelModules: 1
            ProtectKernelTunables: 1
            ProcSubset: pid
            ProtectProc: invisible
            ProtectSystem: full
            RestrictNamespaces: 1
            RestrictRealtime: 1
            RestrictSUIDSGID: 1
            SystemCallArchitectures: native
            NoExecPaths: /
            ExecPaths:
              - -/bin/bash
              - -/bin/sh
              - -/usr/bin/id
              - -/usr/bin/rm
              - -/usr/lib
              - -/usr/lib/apache2
              - -/usr/sbin/apache2
              - -/usr/sbin/apache2ctl
              - -/usr/sbin/apachectl
            CapabilityBoundingSet: CAP_CHOWN CAP_DAC_OVERRIDE CAP_NET_BIND_SERVICE CAP_SETGID CAP_SETUID
            NoNewPrivileges: 1
            # PrivateTmp=true is set in /usr/lib/systemd/system/apache2.service
            # PrivateTmp: 1
            RestrictAddressFamilies: AF_INET AF_INET6 AF_UNIX
            # SocketBindDeny: any
            # SocketBindAllow:
            #   - tcp:443
            #   - tcp:80
            #   - udp:443
            SystemCallFilter:
              - '@system-service'
              - ~@clock @mount @reboot
              - ~memfd_create
            ReadWritePaths:
              - -/etc/apache2/md
              - -/var/cache/apache2/mod_cache_disk
              - -/var/log/apache2
            InaccessiblePaths:
              - -/etc/.git
              - -/etc/.svn
              - -/etc/apt
              - -/etc/redis
              - -/etc/ssh
              - -/etc/sudoers
              - -/etc/sudoers.d
              - -/etc/valkey
              - /boot
              - /dev/shm
              - /root
    pkgs:
      - apache2
    state: enabled
    verify: apache2.service
```

Note that setting [ProtectHome](https://www.freedesktop.org/software/systemd/man/latest/systemd.exec.html#ProtectHome=) to `tmpfs` works with the [users role](https://git.coop/webarch/users) templating a [systemd config per user](https://git.coop/webarch/users/-/blob/master/templates/apache_systemd.conf.j2) to enable the `DocumentRoot` to be in a `/home` directory, eg a `/etc/systemd/system/apache2.service.d/cloud.conf` file for the `cloud` user:

```ini
[Service]
BindPaths=-/home/cloud//php-fpm.sock
BindPaths=-/home/cloud/logs
BindReadOnlyPaths=-/home/cloud/.htpasswd
BindReadOnlyPaths=-/home/cloud/sites
```

## Repository

The primary URL of this repo is [`https://git.coop/webarch/apache`](https://git.coop/webarch/apache) however it is also [mirrored to GitHub](https://github.com/webarch-coop/ansible-role-apache) and [available via Ansible Galaxy](https://galaxy.ansible.com/chriscroome/apache).

If you use this role please use a tagged release, see [the release notes](https://git.coop/webarch/apache/-/releases).

## Copyright

Copyright 2018-2026 Chris Croome, &lt;[chris@webarchitects.co.uk](mailto:chris@webarchitects.co.uk)&gt;.

This role is released under [the same terms as Ansible itself](https://github.com/ansible/ansible/blob/devel/COPYING), the [GNU GPLv3](LICENSE).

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

## Repository

The primary URL of this repo is [`https://git.coop/webarch/apache`](https://git.coop/webarch/apache) however it is also [mirrored to GitHub](https://github.com/webarch-coop/ansible-role-apache) and [available via Ansible Galaxy](https://galaxy.ansible.com/chriscroome/apache).

If you use this role please use a tagged release, see [the release notes](https://git.coop/webarch/apache/-/releases).

## Copyright

Copyright 2018-2026 Chris Croome, &lt;[chris@webarchitects.co.uk](mailto:chris@webarchitects.co.uk)&gt;.

This role is released under [the same terms as Ansible itself](https://github.com/ansible/ansible/blob/devel/COPYING), the [GNU GPLv3](LICENSE).

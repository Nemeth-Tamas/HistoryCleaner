# CELLNET History Cleaner

Interactive local recent-history cleanup for Windows 10 and Windows 11, including Office 2016, 2019, 2021, 2024 and Microsoft 365 (Office 16.0 registry family). Older Office 14.0 and 15.0 local MRU keys are also targeted if present.

The tool runs as the current Windows user, asks before cleaning, and does not target actual documents, activation, email or credentials. It can remove local pinned documents and Quick Access folders. Close Office first. Windows Activity History and Explorer privacy settings require manual confirmation in Windows Settings. Cloud-synced recent items may return. This is visible history cleanup, not a forensic erase or secure disposal tool.

## Deploy on delta3

Clone via SSH using a configured GitHub key (or clone the public repository via HTTPS):

```sh
git clone git@github.com:Nemeth-Tamas/HistoryCleaner.git ~/HistoryCleaner
cd ~/HistoryCleaner
cp .env.example .env
```

Edit .env: set HISTORY_BIND to delta3's current LAN IP if Nginx Proxy Manager runs in a separate container. Keep loopback if the reverse proxy runs directly on the same host. The default backend port is 18765; check that it is free.

```sh
docker compose config
docker compose up -d --build
docker compose ps
docker compose logs --tail=50
```

The HTTP backend serves the exact PowerShell source at / and /HistoryCleaner.ps1, a SHA-256 digest at /HistoryCleaner.ps1.sha256, and a health check at /healthz. It is not a PowerShell runtime and receives no customer history data.

## Public HTTPS

Suggested hostname: clean.ntsexp.site (change if desired).

1. In Cloudflare, create a DNS-only A record named clean pointing to the existing public IPv4 address used by the reverse proxy. Do not add a private LAN address. Only add an AAAA record if IPv6 routing and firewall access to the proxy work.
2. In Nginx Proxy Manager, add a public Proxy Host for the hostname, scheme http, forward hostname/IP delta3's reachable LAN IP, forward port 18765 (or HISTORY_PORT). No authentication or caching. Use a valid publicly trusted Let's Encrypt certificate, enable Force SSL. HTTP-01 requires port 80 to reach NPM; DNS-01 is an alternative. A Cloudflare Origin CA certificate alone is not publicly trusted for DNS-only hosts.
3. Do not forward the backend port from the WAN. Restrict its LAN access to trusted sources / the reverse proxy as appropriate. DNS-only exposes the origin IP and does not provide Cloudflare WAF.
4. Verify HTTPS returns actual script text, not an HTML login or challenge page.

```sh
curl -fsS https://clean.ntsexp.site/healthz
curl -fsS https://clean.ntsexp.site/ -o /tmp/historycleaner-check.ps1
curl -fsS https://clean.ntsexp.site/HistoryCleaner.ps1.sha256
sha256sum /tmp/historycleaner-check.ps1
```

## Windows usage

Review the source and verify the host before executing remote code. Run in the Windows account being cleaned, not a different admin account.

Convenience launcher, after the hostname and TLS are configured:

```powershell
irm https://clean.ntsexp.site | iex
```

Recommended for first use: download, review, then run locally.

```powershell
$p = Join-Path $env:TEMP 'HistoryCleaner.ps1'
Invoke-WebRequest -UseBasicParsing https://clean.ntsexp.site/HistoryCleaner.ps1 -OutFile $p
Get-FileHash $p -Algorithm SHA256
notepad $p
# Once reviewed, run the file under your normal execution policy:
& $p
```

The served checksum is useful for detecting transfer errors; compare with the reviewed GitHub source for independent integrity verification. HTTPS and a trusted deployment are necessary for the convenience launcher.

## Update

```sh
cd ~/HistoryCleaner
git pull --ff-only
docker compose up -d --build
docker compose ps
```

No automatic deployment or updates: the public script changes only when the operator rebuilds the container. Use a reviewed commit when deploying. No live Windows cleanup tests have been performed by the authoring assistant; validate in a disposable Windows user profile before client use.

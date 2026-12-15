# transmission-docker

Ubuntu's `transmission-daemon` package in a Docker image. Nothing more. Images are available for `linux/amd64` and `linux/arm64`. The image is checked daily and a new one is pushed only when the Ubuntu base image or any installed package changed.

## Tags

| Tag              | Description                                 |
| ---------------- | ------------------------------------------- |
| `26.04`          | Latest build on Ubuntu 26.04 LTS            |
| `26.04-YYYYMMDD` | Fixed build, the last 20 builds are kept    |

A new Ubuntu LTS release gets its own tags (e.g. `28.04`).

## Usage

Transmission is configured with `settings.json` in `/config`. The first start creates the default one. Stop the container before editing it, Transmission overwrites the file on exit.

The default settings only allow the web UI from `127.0.0.1`. Set `rpc-whitelist-enabled` to `false` (or adjust `rpc-whitelist`) and set a `download-dir`, e.g. `/downloads`.

### Ports

- `9091/tcp`: web UI and RPC. You can publish it on any host port, e.g. `-p 9092:9091`.
- `51413/tcp+udp`: peer port. This must be the same on the host and in the container, and must match `peer-port` in `settings.json`, because Transmission tells other peers this port. To use another port, change `peer-port` and publish it as the same port, e.g. `-p 51414:51414/tcp -p 51414:51414/udp`.

UPnP and NAT-PMP don't work from inside a Docker bridge network. Set `port-forwarding-enabled` to `false` and forward the peer port to the Docker host on your router.

### User and time zone

Run as a non-root user that owns the config and download directories. The time zone is UTC, set `TZ` to change it.

### Docker

```bash
docker run -d \
  --name transmission \
  --user 1000:1000 \
  --read-only \
  --tmpfs /tmp \
  -e TZ=Europe/Amsterdam \
  -p 9091:9091 \
  -p 51413:51413/tcp \
  -p 51413:51413/udp \
  -v /path/to/config:/config \
  -v /path/to/downloads:/downloads \
  --restart unless-stopped \
  ghcr.io/vuhuy/transmission:26.04
```

### Docker Compose

```yaml
services:
  transmission:
    image: ghcr.io/vuhuy/transmission:26.04
    container_name: transmission
    user: "1000:1000"
    read_only: true
    tmpfs:
      - /tmp
    cap_drop:
      - ALL
    security_opt:
      - no-new-privileges:true
    environment:
      - TZ=Europe/Amsterdam
    ports:
      - "9091:9091"
      - "51413:51413/tcp"
      - "51413:51413/udp"
    volumes:
      - /path/to/config:/config
      - /path/to/downloads:/downloads
    restart: unless-stopped
```

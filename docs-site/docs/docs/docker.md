---
title: Docker
description: Run TavernAI 2 in Docker on a server, NAS, or unRAID.
sidebar:
  order: 25
---

The TavernAI Docker image runs the same server as the [VPS install](/docs/installation/#vps-install): the web interface on port `8800` by default, with no desktop window. Your data lives in folders outside the container, so the container can be replaced at any time.

The image is `ghcr.io/tavernai/tavernai`. It is built from each Linux release.

## Installation

### Docker run

Create the folders for your data first, so they belong to your user:

```bash
mkdir -p ~/tavernai/user_data ~/tavernai/config ~/tavernai/models
```

Start TavernAI:

```bash
docker run -d --name tavernai --restart unless-stopped \
  -p 8800:8800 \
  --user "$(id -u):$(id -g)" \
  -v ~/tavernai/user_data:/app/user_data \
  -v ~/tavernai/config:/config \
  -v ~/tavernai/models:/app/models \
  ghcr.io/tavernai/tavernai:latest
```

### Docker Compose

Create an empty folder and save this as `compose.yaml` inside it:

```yaml
services:
  tavernai:
    image: ghcr.io/tavernai/tavernai:latest
    container_name: tavernai
    restart: unless-stopped
    user: "1000:1000"
    ports:
      - "8800:8800"
    volumes:
      - ./user_data:/app/user_data
      - ./config:/config
      - ./models:/app/models
```

Replace `1000:1000` with your user and group IDs. Run `id -u` and `id -g` to see them.

Create the data folders next to `compose.yaml`, then start TavernAI from that folder:

```bash
mkdir -p user_data config models
docker compose up -d
```

### unRAID

Run this in your server's terminal (either via SSH or the terminal button in the web UI):

```bash
wget -O /boot/config/plugins/dockerMan/templates-user/tavernai.xml \
  https://raw.githubusercontent.com/TavernAI/TavernAI/main/unraid-template.xml
```

Then open the `Docker` tab, click `Add Container`, and choose `TavernAI` from the template list. Check the paths and click `Apply`.

By default, the template stores data in `/mnt/user/appdata/tavernai`. If you already keep models in a shared folder, point the `Models` path at it.

## Open TavernAI

Open TavernAI in your browser:

```text
http://SERVER_IP:8800
```

Replace `SERVER_IP` with the address of the machine running Docker. To use another port, change the first number of the port mapping, for example `3000:8800`.

Before you share this address or open it to the internet, set a password for your TavernAI profile. Open TavernAI, go to your profile settings, and set a profile password.

## Configuration

### Settings

TavernAI runs as the user given with `--user` (`user:` in Compose), or as `1000:1000` if none is given, not as root. That user must be able to write to the `user_data` and `config` folders. If it cannot, TavernAI stops on startup with `Access to the path '/app/config.yaml' is denied`.

To use your time zone in logs, set the `TZ` variable, for example `-e TZ=Europe/Berlin`. unRAID sets it automatically.

Server settings are in `config.yaml` in the `config` folder.

### Data folders

| Container path | Contents |
|---|---|
| `/app/user_data` | Database, chats, cards, imported files, images. |
| `/config` | `config.yaml` and login keys, so you stay signed in after updates. |
| `/app/models` | GGUF models for local generation. Optional. |

Back up `user_data` and `config` to back up TavernAI. Do not delete them when updating.

Logs stay inside the container. TavernAI clears them on every start.

#### Local models and backends

The image includes CPU generation for GGUF models. Put model files in the `models` folder. TavernAI only lists models directly inside that folder, not in subfolders, and the same goes for `mmproj` vision projector files. The folder can be one you share with other apps. If you only use models you add yourself, you can mount it read-only (`:ro`). Downloading models from the interface needs write access.

GPU acceleration is not included. Installing a backend from the interface does not work in Docker.

To connect to Ollama, LM Studio, KoboldCpp, or another backend running on the same machine as Docker, use `http://host.docker.internal:PORT` as the address. Inside the container, `localhost` is the container itself.

On Linux, `host.docker.internal` needs one extra setting.

With `docker run`, add `--add-host=host.docker.internal:host-gateway`.

With Docker Compose, add `extra_hosts` to the `tavernai` service in `compose.yaml`, at the same level as `volumes`:

```yaml
    volumes:
      - ./user_data:/app/user_data
      - ./config:/config
      - ./models:/app/models
    extra_hosts:
      - "host.docker.internal:host-gateway"
```

On unRAID, edit the container, switch to `Advanced View`, and add `--add-host=host.docker.internal:host-gateway` to `Extra Parameters`.

## Updating

Update by downloading the new image and recreating the container. Your data folders stay in place.

With `docker run`, pull the new image, remove the old container, and run the same `docker run` command again:

```bash
docker pull ghcr.io/tavernai/tavernai:latest
docker rm -f tavernai
```

With Docker Compose:

```bash
docker compose pull
docker compose up -d
```

On unRAID, click `Check for Updates` at the bottom of the `Docker` tab, then click `update ready` next to TavernAI.

The update button in `Settings` -> `Updates` does not work in Docker, because the app files are part of the image.

Besides `latest`, every release has version tags such as `2.5.3`, `2.5`, and `2`. Use one of them instead of `latest` to stay on a version. These are the CPU image; each tag also has a `-cpu` alias, such as `2.5.3-cpu` or `cpu` for `latest`.

Back up the `user_data` and `config` folders before updating. A new version can upgrade the database when it first starts, and an older version cannot open an upgraded database. If you start an older image on it, the page still opens but TavernAI does not work, and the container log shows `Downgrade blocked`. To go back to an older version, restore your backup.

Run only one TavernAI container on the same folders at a time.

## Build the image yourself

From a copy of this repository:

```bash
docker build -t tavernai .
```

The build downloads the latest Linux release from GitHub and checks it against the SHA-256 checksum GitHub publishes for it. To build a specific release:

```bash
docker build -t tavernai --build-arg TAVERNAI_VERSION=v2.5.3 .
```

## Next

- [Quick Start](/docs/quick-start/)
- [Updating](/docs/updating/)

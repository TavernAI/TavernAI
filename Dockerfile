# TavernAI 2 container image: the headless backend + web UI from the Linux
# release (the same files install.sh installs). User data goes in volumes at
# /app/user_data, /config and (optionally) /app/models.
#
#   docker build -t tavernai .                                   # latest release
#   docker build -t tavernai --build-arg TAVERNAI_VERSION=v2.5.3 .

# Base image for both stages. ubuntu:latest is the current Ubuntu LTS release;
# the release workflow pins it to a digest and records it in the labels below.
ARG BASE_IMAGE=ubuntu:latest

# ---- Stage 1: download and lay out a release --------------------------------
FROM ${BASE_IMAGE} AS fetch

# Release tag to package; empty means the latest release.
ARG TAVERNAI_VERSION=
# Expected SHA-256 of the tarball; empty means use the digest GitHub reports
# for the release asset.
ARG TAVERNAI_SHA256=
ARG TAVERNAI_REPO=TavernAI/TavernAI

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl jq \
 && rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    api="https://api.github.com/repos/${TAVERNAI_REPO}/releases"; \
    if [ -n "${TAVERNAI_VERSION}" ]; then api="${api}/tags/${TAVERNAI_VERSION}"; else api="${api}/latest"; fi; \
    curl -fsSL "${api}" -o /tmp/release.json; \
    asset="$(jq -c '[.assets[] | select(.name | test("linux-x64\\.tar\\.gz$")) | select(.name | test("map|unprotected"; "i") | not)] | first' /tmp/release.json)"; \
    [ "${asset}" != "null" ] || { echo "No linux-x64 tarball in release ${TAVERNAI_VERSION:-latest}" >&2; exit 1; }; \
    url="$(echo "${asset}" | jq -r .browser_download_url)"; \
    sha="${TAVERNAI_SHA256:-$(echo "${asset}" | jq -r '(.digest // "") | sub("^sha256:"; "")')}"; \
    [ -n "${sha}" ] || { echo "No SHA-256 available for ${url}; pass TAVERNAI_SHA256" >&2; exit 1; }; \
    curl -fsSL "${url}" -o /tmp/tavernai.tar.gz; \
    echo "${sha}  /tmp/tavernai.tar.gz" | sha256sum -c -; \
    mkdir /tmp/x; \
    tar -xzf /tmp/tavernai.tar.gz -C /tmp/x; \
    if [ -d /tmp/x/TavernAI ]; then mv /tmp/x/TavernAI /app; else mv /tmp/x /app; fi; \
    test -x /app/core/TavernAI.Backend; \
    # Desktop launcher and self-updater don't apply in a container: updates
    # come from pulling a new image.
    rm -rf /tmp/release.json /tmp/tavernai.tar.gz /tmp/x \
           /app/TavernAI /app/install-desktop-entry.sh /app/updater /app/tavernai.png

# Writable locations. The app resolves everything from its working directory
# (/app): config.yaml, user_data and logs sit next to the binary.
#  - user_data: mounted directly (the mount point always exists).
#  - config.yaml: a symlink into /config, which is a separate mount because
#    user_data is served over HTTP to logged-in users. The app creates the file
#    through the link on first start.
#  - logs: kept in the container; the app clears them on every start anyway.
#  - models: GGUF files for local generation; mount it only if you use them.
# The ASP.NET login-cookie keys go to $HOME/.aspnet, so HOME is /config too.
# The folders are world-writable so the container can run as any user (--user)
# with named or anonymous volumes; bind-mounted host folders need to be
# writable by that user.
# The release archive ships many files and folders world-writable (including the
# backend binary); make the app files read-only for everyone but root first.
RUN set -eux; \
    chmod -R u=rwX,go=rX /app; \
    rm -rf /app/user_data /app/models /app/logs /app/config.yaml; \
    mkdir -p /app/user_data /app/models /app/logs; \
    chmod 1777 /app/user_data /app/models /app/logs; \
    ln -s /config/config.yaml /app/config.yaml

# ---- Stage 2: runtime ----------------------------------------------------------
# The backend is a self-contained .NET single-file build for glibc. It needs ICU
# and zlib (in the base image); the bundled llama.cpp CPU backend needs OpenMP
# (libgomp1). tzdata makes the TZ variable work. The release workflow tests each
# image before publishing it.
FROM ${BASE_IMAGE}

# The ICU package name includes its version (libicu78 on 26.04), so look it up
# instead of hard-coding it.
RUN set -eux; \
    apt-get update; \
    icu="$(apt-cache pkgnames libicu | grep -E '^libicu[0-9]+$' | sort -V | tail -n 1)"; \
    [ -n "${icu}" ] || { echo "No libicu package found" >&2; exit 1; }; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        ca-certificates "${icu}" libgomp1 tzdata; \
    rm -rf /var/lib/apt/lists/*

COPY --from=fetch /app /app
# Created here, not copied: COPY of a directory creates the destination with
# default permissions instead of the source's.
RUN mkdir -m 1777 /config

# The base this image was built on, and what ubuntu:latest was at the time (the
# release workflow and the daily base image check read these).
ARG BASE_IMAGE
ARG BASE_LATEST_DIGEST=
LABEL org.opencontainers.image.title="TavernAI" \
      org.opencontainers.image.description="TavernAI 2 server and web interface" \
      org.opencontainers.image.source="https://github.com/TavernAI/TavernAI" \
      org.opencontainers.image.url="https://tavernai.net" \
      org.opencontainers.image.base.name="${BASE_IMAGE}" \
      net.tavernai.image.base.latest-digest="${BASE_LATEST_DIGEST}"

# DOTNET_RUNNING_IN_CONTAINER is the variable Microsoft's .NET images set; it lets
# the app tell it's running in a container.
ENV HOME=/config \
    DOTNET_RUNNING_IN_CONTAINER=true

# The app's working directory is its root; don't change it.
WORKDIR /app
USER 1000:1000
VOLUME ["/app/user_data", "/config"]
# The port is `port:` in config.yaml (default 8800); the server binds 0.0.0.0.
EXPOSE 8800

ENTRYPOINT ["/app/core/TavernAI.Backend"]

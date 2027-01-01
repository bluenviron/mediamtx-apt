# mediamtx-apt

[![Publish](https://github.com/bluenviron/mediamtx-apt/actions/workflows/publish.yml/badge.svg?branch=main)](https://github.com/bluenviron/mediamtx-apt/actions/workflows/publish.yml?query=branch%3Amain)

MediaMTX APT Repository for Ubuntu/Debian. Based on GitHub pages and with a fully-visible [workflow](.github/workflows/publish.yml).

## Usage

Install the repository:

```sh
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://bluenviron.github.io/mediamtx-apt/mediamtx.asc -o /etc/apt/keyrings/mediamtx.asc
sudo chmod a+r /etc/apt/keyrings/mediamtx.asc
sudo tee /etc/apt/sources.list.d/mediamtx.sources > /dev/null <<EOF
Types: deb
URIs: https://bluenviron.github.io/mediamtx-apt/
Suites: stable
Components: main
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/mediamtx.asc
EOF
sudo apt update
```

Then install _MediaMTX_:

```sh
sudo apt install mediamtx1
```

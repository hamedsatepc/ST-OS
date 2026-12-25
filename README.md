# ST OS

ST OS is an experimental Linux-based operating system project focused on a modern, cohesive desktop experience.

The project uses the Linux kernel and an Ubuntu-based userspace. Its interface is being developed with Qt 6 and QML. Windows and iOS are design references, not bundled operating-system kernels.

## Current status

The repository contains a Qt 6 desktop-shell prototype with the ST desktop, ST Browser, ST Store preview, ST Terminal shell, independent ST Settings screens, and an in-app ST File Manager. The File Manager supports folder navigation, search, hidden files, create/rename, copy/cut/paste, opening files with their associated applications, and Trash/restore actions.

It is not yet a bootable operating-system image.

## Build the desktop prototype

Dependencies on Ubuntu 24.04 / Linux Mint 22.x:

```bash
sudo apt update
sudo apt install build-essential cmake ninja-build qt6-base-dev qt6-declarative-dev qt6-webengine-dev qml6-module-qtquick-controls qml6-module-qtquick-layouts qml6-module-qtquick-window qml6-module-qtquick qml6-module-qtwebengine
```

Build:

```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
./build/st-os
```

## Project principles

- Linux kernel and Ubuntu userspace
- Qt 6 / QML desktop interface
- VM-first testing
- No modification of a host system during early development
- Security and maintainability over unnecessary complexity

See [docs/architecture.md](docs/architecture.md) and [docs/roadmap.md](docs/roadmap.md).

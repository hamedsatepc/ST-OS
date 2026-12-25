# ST OS

**A modern, hybrid Linux-based operating system.**

ST OS is an independent desktop operating-system project built on the Linux kernel and an Ubuntu LTS userspace. Its goal is to combine the flexibility and openness of Linux, the desktop productivity patterns associated with Windows, and the clarity and consistency of Apple's interface design—without copying proprietary operating systems or implying binary compatibility that does not exist.

> **Project status: Early planning / foundation.** ST OS is not currently a bootable operating system. The first milestone is a reproducible, installable Linux-based prototype.

## Vision

- **Linux foundation:** open technologies, hardware control, package management, and a maintainable system base.
- **Productive desktop:** familiar window management, workspaces, keyboard navigation, and file workflows.
- **Coherent visual design:** a clean shell, dock, quick settings, notifications, and accessible UI.
- **Broad hardware support:** begin with x86_64 PCs, including older machines, while keeping modern hardware in scope.
- **Security and transparency:** least privilege, signed updates where available, clear permissions, and documented components.

## Initial technical direction

| Area | Initial direction |
| --- | --- |
| Architecture | x86_64 |
| Base | Ubuntu LTS (exact release to be pinned after hardware and package evaluation) |
| Kernel | Ubuntu-supported Linux kernel |
| Display stack | Wayland-first; retain an X11 fallback where practical |
| Desktop technology | Qt 6 / QML prototype |
| Windows application support | Optional Wine / Proton integration; not guaranteed for every app |
| Packaging | APT for base system; Flatpak for desktop apps where suitable |
| Installer | Evaluate Calamares after the prototype boots reliably |
| Development | GitHub, documented scripts, reproducible build inputs |

## Repository layout

```text
ST-OS/
├── branding/          # Name, artwork, icons, visual guidelines
├── build/             # Image and root-filesystem build tooling
├── config/            # OS defaults and configuration
├── desktop/           # Desktop shell and UI components
├── docs/              # Architecture, roadmap, development guides
├── installer/         # Installer integration (later milestone)
├── packages/          # Package manifests and package definitions
├── security/          # Security policy, hardening, update design
├── system/            # System services and integration
├── tests/             # Automated and hardware validation
└── tools/             # Developer utilities
```

Directories will be added when their first useful implementation lands; empty placeholders are intentionally avoided.

## Development principles

1. Build on supported upstream components instead of maintaining a private kernel or reimplementing Linux infrastructure.
2. Keep the base system lean; make optional features installable.
3. Separate the desktop shell from system services and image-building tools.
4. Never run build scripts with `sudo` unless a specific privileged operation is required and documented.
5. Test changes in a virtual machine before installing to physical disks.
6. Do not modify a developer's existing partitions during development.
7. Document known limitations and hardware test results.

## Roadmap

See [docs/roadmap.md](docs/roadmap.md) and [docs/architecture.md](docs/architecture.md).

## Current milestone

**Milestone 0 — Project foundation**

- [x] Create the public GitHub repository
- [x] Document the initial architecture and project boundaries
- [ ] Add contribution and security reporting guidance
- [ ] Establish a reproducible development environment
- [ ] Produce the first bootable prototype in a virtual machine

## Contributing

This project is at an early stage. Please open an issue before making large architectural changes. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

The project license will be selected before the first source-code release. Individual upstream components retain their own licenses.

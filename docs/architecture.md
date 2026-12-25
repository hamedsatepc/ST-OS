# ST OS Architecture

## 1. System model

ST OS is a Linux distribution/remix with an independently developed desktop experience and integration layer. It does **not** combine the Windows NT, Linux, and iOS kernels.

```text
Applications
    │
ST desktop shell and system applications
    │
Desktop services (settings, notifications, session integration)
    │
Ubuntu userspace + package ecosystem
    │
Ubuntu-supported Linux kernel
    │
PC hardware (x86_64)
```

## 2. Foundation

The initial base is Ubuntu LTS. The exact LTS release must be pinned in build metadata after checking package availability, hardware support, security maintenance, and the resource requirements of the target machines. Do not silently mix packages from multiple Ubuntu releases.

Use upstream Ubuntu kernel and firmware packages initially. A custom kernel is out of scope until there is a measured, reproducible need.

## 3. Desktop

The first desktop prototype will use Qt 6 and QML. The shell is responsible for presentation and user interaction; privileged system operations belong in narrowly scoped system services, never in the shell process.

Planned shell components:

- Panel and application launcher
- Dock and task/workspace overview
- Window-management integration
- Quick settings and notifications
- Settings application
- File manager integration

The design should be responsive and usable on low-resolution displays. Animation must be optional or reduced automatically when performance is constrained.

## 4. Display and graphics

Target Wayland first, using a mature compositor/session stack. Keep an X11 session available during early hardware validation if it materially improves compatibility. Do not write a compositor as the first milestone.

Use standard Mesa and vendor-supported graphics drivers from the selected Ubuntu base. Proprietary driver installation must remain optional and documented.

## 5. Application compatibility

- Native Linux applications: supported through the Ubuntu package ecosystem.
- Flatpak applications: optional, subject to resource and maintenance trade-offs.
- Windows applications: optional Wine/Proton integration. Compatibility is application-specific and must never be promised universally.
- iOS applications: not a target for desktop execution. iOS is a design reference, not an app compatibility layer.

## 6. Security boundaries

- Keep the normal desktop session unprivileged.
- Use established mechanisms such as polkit for authorization.
- Prefer signed repositories and upstream security updates.
- Do not store credentials, tokens, or signing keys in the repository.
- Keep network-facing services disabled unless required.
- Document every privileged helper and its threat model.

## 7. Build and test strategy

The build must be scriptable and repeatable. Start from a clean Ubuntu LTS environment and generate an image or root filesystem using documented upstream tools. Validate it in a VM before testing on physical hardware.

Physical-disk installation is not part of the initial development loop. Use disposable VM disks and snapshots. Preserve existing user data and partitions.

## 8. Open decisions

- Exact Ubuntu LTS point release / package snapshot
- Desktop session and compositor choice
- Image-building toolchain
- Installer technology
- Minimum RAM, storage, and graphics requirements
- Update and rollback strategy

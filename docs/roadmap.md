# ST OS Roadmap

The roadmap is milestone-based. A milestone is complete only when its acceptance criteria are tested and documented.

## M0 — Project foundation

- [x] Create repository
- [x] Record initial product direction
- [x] Document architecture boundaries
- [ ] Add contribution and security guidance
- [ ] Define a versioning policy

**Exit criteria:** a newcomer can understand the project scope and development process.

## M1 — Reproducible development environment

- [ ] Select and pin the Ubuntu LTS base
- [ ] Document host dependencies
- [ ] Add non-destructive build scripts
- [ ] Add automated lint / validation workflow
- [ ] Produce a minimal root filesystem or live image in a VM

**Exit criteria:** a clean build environment can reproduce the same documented prototype steps.

## M2 — First bootable prototype

- [ ] Boot to a graphical session in a VM
- [ ] Confirm networking, audio, storage, and graphics basics
- [ ] Provide a basic login/session flow
- [ ] Capture known limitations and resource use

**Exit criteria:** prototype boots repeatedly in a VM without touching a host disk.

## M3 — ST Desktop alpha

- [ ] Establish Qt/QML application structure
- [ ] Implement panel and launcher
- [ ] Add dock and workspace overview
- [ ] Add quick settings and notifications
- [ ] Add keyboard navigation and accessibility basics

**Exit criteria:** core desktop interactions work in a test session.

## M4 — System integration

- [ ] Settings application
- [ ] File manager integration
- [ ] Update and package management UX
- [ ] Permission prompts via established authorization services
- [ ] Session and power-management integration

**Exit criteria:** a user can perform common desktop tasks without relying on a terminal.

## M5 — Compatibility and installer

- [ ] Evaluate optional Wine/Proton setup
- [ ] Build installer prototype
- [ ] Test installation on disposable VM disks
- [ ] Validate upgrade and recovery paths

**Exit criteria:** installation and recovery are documented and tested in VMs.

## M6 — Hardware beta

- [ ] Test older Intel integrated graphics
- [ ] Test current AMD and Intel systems
- [ ] Test supported NVIDIA configurations
- [ ] Measure idle RAM, boot time, and responsiveness
- [ ] Publish known hardware compatibility list

**Exit criteria:** documented hardware test matrix and no known data-loss issues.

## M7 — Public preview

- [ ] Freeze release scope
- [ ] Publish checksums and release notes
- [ ] Document installation risks and backup requirements
- [ ] Publish support and vulnerability reporting process

**Exit criteria:** users can evaluate the preview with clear limitations and recovery instructions.

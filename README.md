Small Assembly OS Project

This is a small operating system project written mainly in assembly. It currently includes boot-related code, kernel source files, and some BIN / IMG files.

Current Status

- The project is still under development.
- The main language is assembly.
- It includes some test files and disk images.
- It has not been fully verified yet.

Current Issues

There are problems when booting the system with QEMU. Issues may also occur in VMware, VirtualBox, Hyper-V, and other virtual machines, such as a black screen or failure to boot.

Possible areas to investigate:

- MBR / bootloader
- stage1, stage2, and kernel loading
- Disk reading
- VGA output
- Image packaging
- Compatibility between virtual machines

Project Files

Add a short description for each file:

- boot.bin:
- system.img:
- stage1:
- stage2:
- kernel:
- Other source files:

How to Test

1. Build the project and generate the disk image.
2. Try booting it with QEMU, VMware, or VirtualBox.
3. Record the software version, startup command, and error messages.

Example QEMU command:

qemu-system-x86_64 -drive format=raw,file=system.img

How to Help

Contributions are welcome for:

- Boot failures
- Black screen issues
- Disk reading problems
- Disk image structure
- Virtual machine compatibility
- Source code and build process

When reporting an issue, please include:

- The virtual machine and its version
- The startup command
- Full error messages or screenshots
- Modified files
- The method used to create the image

Notes

This is a research and learning project. Suggestions and fixes are welcome.

# RENUX — x86_64 GNOME 大屏时钟 Buildroot 配置

这是 Buildroot 2026.11 的 br2-external 树（与 `/work/br2-external/tpmdd` 一起使用）。
它负责生成 **x86_64 + GNOME + Qt 6 大屏时钟** 的 ISO 构建配置。

## 构建命令（在宿主机执行）

```bash
docker exec -it buildroot /work/br2-external/renux/build.sh
```

产物（构建完成后，容器内）：

```text
/home/builder/output-renux/images/renux-x86_64.iso
```

`/work/output-renux` 现在是指向这个容器内目录的符号链接。要把它拷回 macOS 宿主机：

```bash
docker cp buildroot:/home/builder/output-renux/images/renux-x86_64.iso ~/项目/buildroot-2026.11/renux-x86_64.iso
```
从现有 `renux_x86_64_gnome_defconfig` 重新生成 `.config`：

```bash
docker exec -it buildroot /work/br2-external/renux/build.sh configure
```

不要手工改 `/work/output-renux/.config`；改 `configs/renux_x86_64_gnome_defconfig` 后运行上面的 configure，再构建。
`build.sh` 会设置 `BR2_EXTERNAL="/work/br2-external/tpmdd /work/br2-external/renux"`，
构建目录为容器内的 `/home/builder/output-renux`（`/work/output-renux` 是指向它的符号链接；可由 `RENUX_BUILD_DIR` 覆盖）。

> 已禁用 `BR2_PER_PACKAGE_DIRECTORIES`：Docker Desktop for macOS 的 `/work` bind mount 不允许对符号链接做硬链接，Buildroot 的 per-package `rsync --link-dest` 会报 `Operation not permitted`。本配置不使用 top-level parallel build，普通 `BR2_JLEVEL=8` 并行不受影响。
>
> **不要把输出目录放回 /work 的普通目录。** `/work` 来自 macOS 默认的大小写不敏感 APFS 共享，glibc 2.44 会同时写 `stamp.os` 和 `stamp.oS`，两者在 /work 上会互相覆盖，导致 `No rule to make target '.../localedata/stamp.os'`。因此 output 已放到容器内大小写敏感的 `/home/builder/output-renux`，并在 `/work/output-renux` 留了符号链接；`build.sh` 在全新情况下也会自动重建这个链接。这个路径在 macOS 宿主机上不可直接访问，请用上面的 `docker cp`。

## 已配置的镜像特性

- 目标：x86_64，内部 Buildroot 工具链（glibc、C++、GCC 15），systemd 初始化。
- 内核：Linux 6.12.120 自定义配置，`CONFIG_LOCALVERSION="-renux1"`，因此版本为 `6.12.120-renux1`。
- 图形：GNOME Shell / GDM（Wayland），Mutter；Mesa 含 i915/iris/radeonsi/llvmpipe/softpipe/virgl。
- 开机：GDM 自动登录 `renux` → GNOME 会话 → autostart `/usr/bin/renux-clock`。
- 大屏时钟：Qt 6 Widgets 程序，`showMaximized()` + 无边框，**不隐藏 GNOME 顶栏**；
  dconf 关闭锁屏、息屏、休眠和用户扩展，24 小时制时钟。
- 字体：DejaVu、Cantarell；网络：NetworkManager；音频：PipeWire + WirePlumber。
- 输出：`renux-x86_64.iso`，卷标 `RENUX_X86_64`，带 GRUB2 BIOS + UEFI 引导。

## 默认账号 / 启动参数

- 自动登录用户：`renux`，密码 `renux`；root 密码也是 `renux`。**刷到实际设备前请在配置中修改。**
- systemd 默认目标：`graphical.target`；tty2 起有 getty。
- 内核启动参数：`root=/dev/ram0 rootwait rw console=tty0 quiet`（initramfs 加载根文件系统）。

## 写 U 盘 / 启动

ISO 用 xorriso 的 `-isohybrid-gpt-basdat` 写入了 UEFI 可启动的 GPT 基本数据区，
**UEFI 机器可直接 dd 到 U 盘**；BIOS 启动目前只支持 CD/虚拟机（没有 BIOS USB hybrid MBR）。

```bash
lsblk                         # 确认 U 盘设备，例如 /dev/sdX（写整块设备，不是分区）
sudo dd if=~/项目/buildroot-2026.11/renux-x86_64.iso of=/dev/sdX bs=4M status=progress conv=fsync
sync
```

在固件中选择 UEFI 启动；本镜像的 GRUB 未签名，若启用了 Secure Boot 需要关闭。

## 文件说明

```text
build.sh                                 # 配置/构建辅助脚本（容器内运行）
configs/renux_x86_64_gnome_defconfig     # Buildroot 主 defconfig
board/renux/linux.config                 # Linux 6.12.120 内核配置（含 -renux1）
board/renux/grub.cfg                     # GRUB 启动菜单
board/renux/grub-efi-builtin.cfg         # EFI BOOTX64.EFI 内嵌查找脚本
board/renux/post-build.sh                # 修正 GNOME 会话、typelib/mime、dconf 编译等
board/renux/users.txt                    # renux 用户
board/renux/rootfs-overlay/              # PAM、GDM、dconf、autostart、systemd preset、NM 配置
package/renux-clock/                     # Qt 6 大屏时钟源码和 Buildroot 包
```

## 缓存

容器把 `/cache/dl` 挂载到卷 `buildroot-env_buildroot-dl`，把 `/cache/ccache` 挂载到
`buildroot-env_buildroot-ccache`；复用同一容器再次构建可以继续使用已下载源码和 ccache。

## GitHub Actions 手动构建与 Release

仓库根目录的 `.github/workflows/build-renux.yml` 只在 Actions 页面手动触发（`workflow_dispatch`），没有 `push` 触发器，也不会推送任何提交。

1. 将该工作流提交到 GitHub 仓库的默认分支后，打开 Actions → Build RENUX x86_64 ISO → Run workflow。
2. `tag` 可留空，默认是 `renux-build-<run_number>`；也可填一个自定义且尚不存在的 Release tag。
3. 构建成功后会在该 tag 创建 GitHub Release。Release 资源包含：
   - `renux-x86_64.iso`；若大于 2,000,000,000 字节则切成 `renux-x86_64.iso.part-NN`（每片 1.8 GiB）；
   - `renux-x86_64.iso.sha256`（始终是完整 ISO 的 SHA-256）；
   - `renux-x86_64.config` 和含合并、校验、写盘说明的 `README.txt`。

流程使用 `ubuntu-24.04` runner：安装 Buildroot 宿主依赖和 UTF-8 locale，清理 runner 的预装大文件，准备 `/cache/dl`、`/cache/ccache`，以 `RENUX_BUILD_DIR=<workspace>/output-renux` 运行 `build.sh configure`，再以 `BR2_JLEVEL=4` 构建。`actions/checkout` 不保留凭据；只有带 `contents: write` 的 `GITHUB_TOKEN` 用于 `gh release view/create`。

## 已做的检查

- 用本 defconfig 生成 `/work/output-renux/.config`，再运行 `olddefconfig`：所有配置项与依赖解析成功。
- 以 Linux 6.12.120 的真实 Kconfig 运行 `ARCH=x86_64 make olddefconfig`：有效配置项均保留，`CONFIG_LOCALVERSION="-renux1"`；`AUTOFS4_FS`、`SYSFS_DEPRECATED` 是 6.12 已移除的旧符号（`AUTOFS_FS` 已开启）。
- `printvars` 已确认 ISO 文件名、`-isohybrid-gpt-basdat`、卷标、rootfs overlay 和 post-build 路径。
- 本仓库不包含 Buildroot 源码；源码已挂载在容器的 `/work`。
- 首次构建在 glibc 2.44 的 `localedata/stamp.os` 处失败：根因是 `/work` 大小写不敏感，`stamp.os` 与 `stamp.oS` 冲突。把 output 移到容器内 ext4（大小写敏感）并清理重建 glibc 后，glibc 已经通过。
- 输出搬家后，旧 host 工具的 RUNPATH 仍指向 `/work/output-renux/host/lib`，而 Buildroot 计算出的 `HOST_DIR` 是 `/home/builder/output-renux/host`，导致 host-gcc-final 的 RPATH 校验失败。已用 patchelf 把 host/bin、host/sbin 中 44 个带旧路径的可执行文件 RUNPATH 统一改为 `/home/builder/output-renux/...`；Buildroot 的 `check-host-rpath` 现在返回 0。备份在容器 `/home/builder/renux-rpath-backup-20261227-152058.tar.gz`。
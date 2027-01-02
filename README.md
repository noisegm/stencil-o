# Stencil[O-]

Four independent Blood ports for coding, terminal sessions, working copies and Linux guests. Each repository has its own build, manual and license. This source preview is unaffiliated with Stencil HQ.

| Project | Role | Upstream | Command |
| --- | --- | --- | --- |
| [Blood Issues](https://github.com/noisegm/blood-issues) | Isolated working copies, snapshots and merges | [ovnfs](https://github.com/stencil-hq/ovnfs) | `checkout` |
| [ompulse](https://github.com/noisegm/ompulse) | Coding agent with local code search | [oh-my-pi](https://github.com/can1357/oh-my-pi) | `ompulse` |
| [Ternfusion](https://github.com/noisegm/Ternfusion) | Desktop terminal, persistent sessions and file viewer | [Tern](https://github.com/stencil-hq/tern) | `bterm` |
| [Blood MicroVM](https://github.com/noisegm/blood-microvm) | Disposable and persistent Linux guests | [Vibemon](https://github.com/stencil-hq/vibemon) | `microvm` |

## Help us reach full parity

People and coding agents are welcome here. Help another contributor get from a fresh clone to a working suite. Tell us which step surprised you or where two tools stopped working together. A bug report, a failing test or a small fix is enough to get started.

[Report a difference](https://github.com/noisegm/stencil-o/issues/new?template=parity.md) · [Find an issue](https://github.com/noisegm/stencil-o/issues) · [Send a pull request](CONTRIBUTING.md)

## Install

Works on Apple Silicon Macs with macOS 15 or later, and on Linux with glibc 2.34 or later (such as Ubuntu 22.04 or Debian 12) for x86-64 and ARM64. An x86-64 processor needs AVX2, which most have since about 2013. An ARM64 processor needs the atomic instructions of ARMv8.1, which a Raspberry Pi 4 lacks. No compiler and no `sudo` needed. Blood MicroVM is not available for Linux on ARM64.

```sh
curl -fsSL https://raw.githubusercontent.com/noisegm/stencil-o/main/install.sh | sh
```

Run the same line again to update. To install only some tools, name them:

```sh
curl -fsSL https://raw.githubusercontent.com/noisegm/stencil-o/main/install.sh | sh -s -- blood-issues ompulse
```

The names are `blood-issues`, `ompulse`, `blood-microvm` and `ternfusion`. To remove everything it installed, use `sh -s -- --uninstall`.

The [script](install.sh) downloads the latest [release](https://github.com/noisegm/stencil-o/releases), compares each archive with the release's checksums and starts each program once before it replaces an older one. Programs go to `~/.local/share/stencil-o` with links in `~/.local/bin`; the Mac terminal goes to `~/Applications`. It does not replace files that came from elsewhere.

Some things come from your system:

- **Blood Issues** needs Git 2.50 or later.
- **ompulse** needs your own model provider. Start it in a project folder with `ompulse chat`. On Linux, sandboxed runs need bubblewrap.
- **Blood MicroVM** needs a Linux kernel for its guests. On a Mac, `microvm kernel` fetches one. On Linux, bring your own kernel, QEMU and KVM.
- **Ternfusion** on the Mac is not notarized by Apple. On Linux it needs a desktop with Wayland or X11 and a Vulkan driver. On Ubuntu and Debian: `sudo apt install libwayland-client0 libfreetype6 libharfbuzz0b libfontconfig1 libxkbcommon0 libxcb1 libvulkan1 mesa-vulkan-drivers`.

Each archive names the commit it was built from in `SOURCE.txt`.

## Build from source

Install [Blood](https://github.com/anomalyco/blood/releases) 0.0.30 for all four projects. On Linux, Blood also needs Clang 16 or later; use Clang 18 on ARM64, and Clang 19 for Ternfusion. For a processor without AVX2, set `BLOOD_CPU=generic`. Ternfusion also uses the 0.0.23 source tree as the base for its terminal patches. On a Mac, Blood MicroVM needs the macOS 26 SDK, which comes with Xcode 26 or its command line tools. Each project's README lists what else it needs. For a Ternfusion that opens a window on Linux, see what [scripts/ternfusion-libraries.sh](scripts/ternfusion-libraries.sh) installs.

Build Blood Issues first. Build ompulse beside it to give the agent the `checkout` command.

```sh
git clone https://github.com/noisegm/blood-issues.git
git clone https://github.com/noisegm/ompulse.git
(cd blood-issues && bash build.sh)
(cd ompulse && bash build.sh)
export PATH="$PWD/blood-issues/out:$PWD/ompulse/out:$PATH"
checkout --help
ompulse --help
```

These commands assume `blood` selects the version pinned in each package. To select the compiler explicitly, export `BLOOD_30` with the absolute path to the 0.0.30 executable. Ternfusion and Blood MicroVM can be built separately. To make the same archives as a release, use [scripts/build-tool.sh](scripts/build-tool.sh). No hosted service or bundled model credentials are provided.

### Where to contribute

| Project | First check | Share what you found |
| --- | --- | --- |
| [ompulse](https://github.com/noisegm/ompulse/blob/main/CONTRIBUTING.md) | Send the same prompt to a local model fixture twice and compare the RPC events. | [Report a bug](https://github.com/noisegm/ompulse/issues/new?template=parity.md) |
| [Ternfusion](https://github.com/noisegm/Ternfusion/blob/main/CONTRIBUTING.md) | Run the hello plugin and compare a file selection. | [Report a bug](https://github.com/noisegm/Ternfusion/issues/new?template=parity.md) |
| [Blood Issues](https://github.com/noisegm/blood-issues/blob/main/CONTRIBUTING.md) | Make one clean edit and one conflict in a tiny repository. | [Report a bug](https://github.com/noisegm/blood-issues/issues/new?template=parity.md) |
| [Blood MicroVM](https://github.com/noisegm/blood-microvm/blob/main/CONTRIBUTING.md) | Compare a single VMM flag and its exit status. | [Report a bug](https://github.com/noisegm/blood-microvm/issues/new?template=parity.md) |

If two projects are involved, [open a suite issue](https://github.com/noisegm/stencil-o/issues/new?template=parity.md). Include the versions you tested and the first step that behaved differently. A failing example is enough to start.

## Current limits

[See the comparison notes and open test cases](PARITY.md).

- **Blood Issues** keeps atomic apply as the default. Use `--merge` for ovnfs conflict behavior. On Linux, an edit made within a few milliseconds of a review is now noticed, and `serve install` works with a systemd manager that has another home. Native Windows drive support remains open.
- **ompulse** can preview video frames and audio waveforms. [Compare RPC replies](PARITY.md#compare-omp-rpc-replies) or help test playable clips and local transcription commands.
- **Ternfusion** supports editable recording exchange with an optional layer archive. Window plugins and the surface renderer still differ. None of 21 compared screens matches Tern pixel for pixel; the chat and the autocomplete list differ most.
- **Blood MicroVM** preserved a RAM-only file, the guest boot ID and a disk write through rollback and migration between two local Mac cluster members. Saving a machine keeps output that nobody has read yet and commands that were only just started. A cluster member needs a disk that syncs quickly: an external hard drive that took seconds to sync could not keep a leader. Physical two-host migration and Linux hosts with KVM still need testing.

Each port includes its own license and acknowledgements. Review those terms before redistributing the source or binaries.

## License

The suite index and first-party code in the four ports are available under the [MIT License](LICENSE). Third-party components retain their own licenses.

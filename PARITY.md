# Help verify a behavior

A matching option name is a starting point. To show a match, run the same input on a specific upstream version and a specific port commit, then compare the results. A counterexample with a small fixture is just as useful as a fix.

## Pick a comparison

| Port | Reference | Evidence so far | What to try next |
| --- | --- | --- | --- |
| [ompulse](https://github.com/noisegm/ompulse/blob/main/CONTRIBUTING.md) | [oh-my-pi 19.9.1](https://github.com/can1357/oh-my-pi/tree/v19.9.1) | All 79 RPC command names appear in the dispatcher. This checks names only. | Compare prompt results after a cancelled retry. Compare prediction feedback and voice events with a local test provider. |
| [Ternfusion](https://github.com/noisegm/Ternfusion/blob/main/CONTRIBUTING.md) | [Tern 1.0.7](https://github.com/stencil-hq/tern/tree/v1.0.7) | The hello window fixture loaded in the Luau host. All 60 frames of one flat recording kept their pixels, dimensions and timestamps through ZIP conversion. Tern rendered identical contact sheets at 0, 0.25, 0.5 and 0.75 seconds. | Compare editable layers, high-DPI sizing, nonuniform beat times and toolbar placement. |
| [Blood Issues](https://github.com/noisegm/blood-issues/blob/main/CONTRIBUTING.md) | [ovnfs 0.2.6](https://github.com/stencil-hq/ovnfs/tree/v0.2.6) | All 31 verbs in the ovnfs help appear in checkout. Both JSON flag positions return the four upstream keys. A Mac guest edited a copy and a mounted checkout. | Compare file metadata on a Linux mount and retry a mixed conflict. |
| [Blood MicroVM](https://github.com/noisegm/blood-microvm/blob/main/CONTRIBUTING.md) | [Vibemon 0.4.1](https://github.com/stencil-hq/vibemon/tree/4023d599c5c5aee3f46a27f8991baed82e1307f6) | A Linux guest on QEMU 11.0.3 under TCG kept its process ID and random token across a local snapshot and restore. | On disposable guests only, try two compatible Linux hosts. Check the sandbox ID, guest process counter and disk together. |

## Compare checkout with ovnfs

Install ovnfs 0.2.6 and build Blood Issues. Put both binaries on your PATH or set `OVNFS_BIN` and `CHECKOUT_BIN` to their absolute paths. Run this from the suite index with Python 3 and Git.

```sh
python3 compare-checkout.py
```

The [comparison script](compare-checkout.py) uses a temporary Git repository, gives each tool a clean home and stops the temporary ovnfs daemon. It compares two manifest locks and six complete `explain` records. If the tools disagree, it prints the first mismatched result. Include that output and the two versions in a report.

The full `plan --json` responses still differ. For example, ovnfs groups files under `source` and returns a list of repositories. The port has top-level file counts and a single upstream. Secrets and Python environments have stricter local protections in the port.

## Test a checkout inside a guest

The Blood 0.0.30 builds passed this integration test on Apple Silicon. The guest reads two files, changes a file and creates another. The test checks that the source stays untouched until apply, then checks the results on disk.

Build [Blood Issues](https://github.com/noisegm/blood-issues#build) and [Blood MicroVM](https://github.com/noisegm/blood-microvm#build) in sibling directories. Use a disposable test environment with Node.js, a working virtualization setup, a compatible Linux guest kernel and support for local mounts. Run these commands from their parent directory with `MICROVM_KERNEL` set to the absolute path to that kernel.

```sh
export CHECKOUT_BIN="$PWD/blood-issues/out/checkout"
export MICROVM_BIN="$PWD/blood-microvm/out/microvm"
export MICROVM_TOOLS_DIR="$PWD/blood-microvm/tools/microvm"
node --test blood-issues/tools/checkout/vm.test.mjs
```

Look for two passes. The second case requests `--lazy` and checks the mount table. Include both case names and any skips in a report.

## Differences to keep in view

- Blood Issues defaults to atomic apply. Compare `checkout apply NAME --merge` against the ovnfs default. Keep source repositories and state directories separate. The version string identifies the port and the Go version is empty. Use plain `checkout version` to see the compiler.
- Ternfusion exposes plugin actions as commands. Registering a style does not prove a visible match. A pair of cropped screenshots helps.
- The optional MicroVM external backend runs Vibemon itself. Label results from it separately. Native remote filesystem support and cross-host migration remain open. Mac moves cold-boot. **Back up disposable guests before testing cluster moves.** A failed restore after ownership changes can lose the source copy.
- ompulse preview images show a video frame or audio waveform. Native media attachments and transcript support are separate tests.

## Share a result

[Choose a port](README.md#where-to-contribute) or [report a suite issue](https://github.com/noisegm/stencil-o/issues/new?template=parity.md). Include the input, versions, platform and exact difference. If you have a regression test, a draft PR is welcome even while it fails. If you only have one platform, name the one you need someone else to try.

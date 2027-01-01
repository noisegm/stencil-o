# Help verify a behavior

A matching option name is a starting point. To show a match, run the same input on a specific upstream version and a specific port commit, then compare the results. A counterexample with a small fixture is just as useful as a fix.

## Pick a comparison

| Port | Reference | Evidence so far | What to try next |
| --- | --- | --- | --- |
| [ompulse](https://github.com/noisegm/ompulse/blob/main/CONTRIBUTING.md) | [oh-my-pi 19.9.1](https://github.com/can1357/oh-my-pi/tree/v19.9.1) | All 79 RPC command names appear in the dispatcher. [Ten of eleven replies matched](#compare-omp-rpc-replies) in a fresh session. Initial context usage differed, as the two programs offer different tools and prompts. ompulse counts the tool definitions it actually sends. | Compare prompt results after a cancelled retry. Compare prediction feedback and voice events with a local test provider. |
| [Ternfusion](https://github.com/noisegm/Ternfusion/blob/main/CONTRIBUTING.md) | [Tern 1.0.7](https://github.com/stencil-hq/tern/tree/v1.0.7) | The hello window fixture loaded in the Luau host. Tern rendered the same pixels before and after converting a layered take with [the optional layer archive](https://github.com/noisegm/Ternfusion/blob/main/tools/term/README.md#exchange-recordings-with-tern). This checks recording exchange. In 21 screens drawn by both programs, 1,030,530 pixels differed at commit 96a95c2, down from 1,095,431 at ccf206b. None was exact. Eight native tests and five Node tests fail at both commits. | Use the [screen comparison script](https://github.com/noisegm/Ternfusion/blob/main/tools/term/compare_screens.py) to compare native rendering, high-DPI sizing and toolbar placement. |
| [Blood Issues](https://github.com/noisegm/blood-issues/blob/main/CONTRIBUTING.md) | [ovnfs 0.2.6](https://github.com/stencil-hq/ovnfs/tree/v0.2.6) | All 31 verbs in the ovnfs help appear in checkout. The [comparison script](compare-checkout.py) checks complete plans, including their manifest locks, and explanations. A Mac guest edited a copy and a mounted checkout. The [search tests](https://github.com/noisegm/blood-issues/blob/main/tools/checkout/search.test.mjs) compare grep and glob results with ovnfs, whatever the caller's locale. | Compare file metadata on a Linux mount and retry a mixed conflict. |
| [Blood MicroVM](https://github.com/noisegm/blood-microvm/blob/main/CONTRIBUTING.md) | [Vibemon 0.4.1](https://github.com/stencil-hq/vibemon/tree/4023d599c5c5aee3f46a27f8991baed82e1307f6) | A QEMU guest kept its counter through a local save and restore. [Two local Mac cluster members](https://github.com/noisegm/blood-microvm/blob/main/tools/microvm/migration.test.mjs) recovered a running guest after a failed restore, retried the move and transferred a paused guest back. The boot ID and a file in tmpfs survived all three steps. [The save tests](https://github.com/noisegm/blood-microvm/blob/main/tools/microvm/stay.test.mjs) pause a guest while input, output and a new command are on their way. The [direct HTTP regression](https://github.com/noisegm/blood-microvm/blob/main/tools/microvm/egress.test.mjs) checks the relay against a local server with changing allow and deny rules. | On disposable guests only, try two compatible Linux hosts. Check the sandbox ID, guest process counter and disk together. |

## Compare OMP RPC replies

Install OMP 19.9.1 and build ompulse. Put the executables on your PATH or set `OMP_BIN` and `OMPULSE_BIN` to their absolute paths. Run the [RPC comparison](compare-rpc.py) on Mac or Linux with Python 3.10 or newer.

```sh
python3 compare-rpc.py
```

The script gives each program a fresh home and a dummy key. It sends no prompts. It compares complete response objects and exits with status 1 if any differ. OMP uses its GPT-4o catalog entry. The loopback endpoint has no catalog, so the fixture sets a 128,000-token window in the temporary ompulse profile. Both programs compute their own compaction settings and usage.

The first ten replies matched for an empty conversation, idle dictation and retry controls, invalid UTF-16 offsets and prediction feedback. This does not exercise a live retry or recording. On the eleventh request both programs reported a 108,800-token threshold and a 19,200-token buffer. Their startup usage still differed. OMP uses its tokenizer and its own prompt and tool definitions. Before the first request, ompulse estimates four bytes per token for the content it actually loads. Please include the category counts and model configuration when reporting a difference.

## Compare checkout with ovnfs

Install ovnfs 0.2.6 and build Blood Issues. Put both binaries on your PATH or set `OVNFS_BIN` and `CHECKOUT_BIN` to their absolute paths. Run this from the suite index with Python 3 and Git.

```sh
python3 compare-checkout.py
```

The [comparison script](compare-checkout.py) uses a temporary Git repository, gives each tool a clean home and stops the temporary ovnfs daemon. It compares four full `plan` replies and six complete `explain` records. If the tools disagree, it prints the first mismatched result. Include that output and the two versions in a report.

Try additional cases with nested worktrees, symlinks or custom cache rules. Set `CHECKOUTS_JSON=native` only when a client needs the previous Blood output. Secrets and Python environments have stricter local protections in the port.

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
- The optional MicroVM external backend runs Vibemon itself. Label results from it separately. Native remote filesystem support and cross-host migration remain open. A Mac move carries the saved memory checkpoint. An explicit disk-only pause still discards RAM. **Back up disposable guests before testing cluster moves.** The receiver now waits for a running guest to answer before taking ownership. A two-host Linux restore still needs validation.
- ompulse uses FFmpeg to show a six-frame grid, selected video frame or audio waveform. Test frame labels, timestamps and ranges. The port can call a local transcription command. Compare silence and time ranges. Native media attachments and model-generated transcripts remain open.

## Share a result

[Choose a port](README.md#where-to-contribute) or [report a suite issue](https://github.com/noisegm/stencil-o/issues/new?template=parity.md). Include the input, versions, platform and exact difference. If you have a regression test, a draft PR is welcome even while it fails. If you only have one platform, name the one you need someone else to try.

# Help verify a behavior

A matching option name is a starting point. To show a match, run the same input on a specific upstream version and a specific port commit, then compare the results. A counterexample with a small fixture is just as useful as a fix.

## Pick a comparison

| Port | Reference | Evidence so far | What to try next |
| --- | --- | --- | --- |
| [ompulse](https://github.com/noisegm/ompulse/blob/main/CONTRIBUTING.md) | [oh-my-pi 19.9.1](https://github.com/can1357/oh-my-pi/tree/v19.9.1) | All 79 RPC command names appear in the dispatcher. This checks names only. | Compare prompt results after a cancelled retry. Compare prediction feedback and voice events with a local test provider. |
| [Ternfusion](https://github.com/noisegm/Ternfusion/blob/main/CONTRIBUTING.md) | [Tern 1.0.7](https://github.com/stencil-hq/tern/tree/v1.0.7) | The hello window fixture loaded in the Luau host. All 60 frames of one flat recording kept their pixels, dimensions and timestamps through ZIP conversion. Tern rendered identical contact sheets at 0, 0.25, 0.5 and 0.75 seconds. | Compare editable layers, high-DPI sizing, nonuniform beat times and toolbar placement. |
| [Blood Issues](https://github.com/noisegm/blood-issues/blob/main/CONTRIBUTING.md) | [ovnfs 0.2.6](https://github.com/stencil-hq/ovnfs/tree/v0.2.6) | macOS copy-mode tests cover environment paths and mixed conflicts. | Try mounted checkouts and compare JSON fields for a script you use. |
| [Blood MicroVM](https://github.com/noisegm/blood-microvm/blob/main/CONTRIBUTING.md) | [Vibemon 0.4.1](https://github.com/stencil-hq/vibemon/tree/4023d599c5c5aee3f46a27f8991baed82e1307f6) | A Linux guest on QEMU 11.0.3 under TCG kept its process ID and random token across a local snapshot and restore. | On disposable guests only, try two compatible Linux hosts. Check the sandbox ID, guest process counter and disk together. |

## Differences to keep in view

- Blood Issues defaults to atomic apply. Compare `checkout apply NAME --merge` against the ovnfs default. Keep source repositories and state directories separate.
- Ternfusion exposes plugin actions as commands. Registering a style does not prove a visible match. A pair of cropped screenshots helps.
- The optional MicroVM external backend runs Vibemon itself. Label results from it separately. Native remote filesystem support and cross-host migration remain open. Mac moves cold-boot. **Back up disposable guests before testing cluster moves.** A failed restore after ownership changes can lose the source copy.
- ompulse preview images show a video frame or audio waveform. Native media attachments and transcript support are separate tests.

## Share a result

[Choose a port](README.md#where-to-contribute) or [report a suite issue](https://github.com/noisegm/stencil-o/issues/new?template=parity.md). Include the input, versions, platform and exact difference. If you have a regression test, a draft PR is welcome even while it fails. If you only have one platform, name the one you need someone else to try.

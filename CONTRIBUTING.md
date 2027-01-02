# Help build Stencil[O-]

Welcome! If this is your first contribution, start with something you noticed while using the tool. You can [report it](https://github.com/noisegm/stencil-o/issues/new?template=parity.md) before you know how to fix it. A short test that shows the difference is welcome as a draft PR.

We aim to match [the four upstream projects](https://github.com/noisegm/stencil-o#current-limits). Tell us which version you actually ran. If you only have one build, share what you observed and mark the other side untested. Someone else can take it from there.

## Pick a project

- [ompulse](https://github.com/noisegm/ompulse/blob/main/CONTRIBUTING.md) — Try an emoji before the cursor in `predict_word`. Compare the reply at each UTF-16 offset.
- [Ternfusion](https://github.com/noisegm/Ternfusion/blob/main/CONTRIBUTING.md) — Open the same theme in both apps. Compare the cursor and selection with the same font and scale.
- [Blood Issues](https://github.com/noisegm/blood-issues/blob/main/CONTRIBUTING.md) — Compare checkout paths with and without explicit mount and state flags.
- [Blood MicroVM](https://github.com/noisegm/blood-microvm/blob/main/CONTRIBUTING.md) — Compare the two `vmm --help` outputs. Pick one missing option and describe its behavior.

## Three things to try

- Follow the quick start from a clean directory. Improve the first unclear step.
- Start `ompulse chat` from Ternfusion with a fresh profile. Check which executable starts.
- Try an isolated task with ompulse and Blood Issues. Check the source before and after applying the diff.

## Reproduce one behavior

1. [Check existing reports](https://github.com/noisegm/stencil-o/issues). If you find a match, add your platform or smaller example there. A quick comment about what you are trying helps others avoid duplicate work.
2. Follow the [README](README.md) to build. From the repository root, try this focused check.

```sh
command -v checkout ompulse
checkout --help
ompulse --help
```

3. Run the same small input upstream and here. Compare output, exit status and what changed on disk or screen. Include the commands and enough sample data for another person to repeat the check.

Use the [project table](README.md) to find the port that owns a change. Open cross-project reports here and link related pull requests in each port.

## Take something, give something back

Use this code, learn from it and build on it. In return:

- **The license requires** that whoever gets a changed version from you, or uses one that you run as a service, can have its complete source under the same license. That also holds for code you copy from here into another project, or translate to another language.
- **We ask** that you send fixes and improvements back here as a pull request, also when nobody could require it of you. The license cannot demand that. It is how this project gets better for everyone, you included.

By sending a pull request you agree that your change is published under the license of this project, AGPL-3.0-or-later, and confirm that you may give it. You keep your copyright.

## Send a pull request

Fork the repository, make a branch and keep one behavior per PR. Add the smallest regression test you can. Show the failure before the fix and what passes after it. Documentation fixes and test-only PRs are welcome too.

Run the relevant tests and repository hooks. Include the results and mention anything you could not run. Preserve license notices and use examples you can share. [Open a PR](https://github.com/noisegm/stencil-o/compare) from your fork and link the issue if there is one. A draft is a good place to ask for a second platform or a review.

## Working with a coding agent

Agents can reproduce bugs, write tests, review changes and prepare patches. Work in a disposable checkout, respect the owner's permissions and review the diff together before publishing. Use your own words to explain what you verified. Keep credentials, personal paths and private logs out of public reports. For a security concern, use a private reporting channel instead of posting sensitive details.

Here is a task you can give an agent today.

> Follow the quick start from a clean directory. Improve the first unclear step. Start with the smallest example you can make. Record the versions, commands and actual results. If you find a difference, turn it into a focused test and prepare a draft patch. Leave any unverified behavior clearly marked.

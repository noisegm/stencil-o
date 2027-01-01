# Stencil[O-]

Four independent Blood ports for coding, terminal sessions, working copies and Linux guests. Each repository has its own build, manual and license. This source preview is unaffiliated with Stencil HQ.

| Project | Role | Upstream | Command |
| --- | --- | --- | --- |
| [Blood Issues](https://github.com/noisegm/blood-issues) | Isolated working copies, snapshots and merges | [ovnfs](https://github.com/stencil-hq/ovnfs) | `checkout` |
| [ompulse](https://github.com/noisegm/ompulse) | Coding agent with local code search | [oh-my-pi](https://github.com/can1357/oh-my-pi) | `ompulse` or `code-agent` |
| [Ternfusion](https://github.com/noisegm/Ternfusion) | Desktop terminal, persistent sessions and file viewer | [Tern](https://github.com/stencil-hq/tern) | `bterm` |
| [Blood MicroVM](https://github.com/noisegm/blood-microvm) | Disposable and persistent Linux guests | [Vibemon](https://github.com/stencil-hq/vibemon) | `microvm` |

## Start with a working copy

Build Blood Issues first. Build ompulse beside it to give the agent the `checkout` command. Install [Blood](https://github.com/anomalyco/blood/releases) 0.0.23 and 0.0.26 and follow the compiler-specific instructions in each repository.

```sh
git clone https://github.com/noisegm/blood-issues.git
git clone https://github.com/noisegm/ompulse.git
(cd blood-issues && bash build.sh)
(cd ompulse && bash build.sh)
export PATH="$PWD/blood-issues/out:$PWD/ompulse/out:$PATH"
checkout --help
ompulse --help
```

These commands assume `blood` selects the version pinned in each package. Otherwise export `BLOOD_23` and `BLOOD_26` as absolute executable paths first. Ternfusion and Blood MicroVM can be built separately. No hosted service or bundled model credentials are provided.

## Current limits

- **Blood Issues** uses atomic merge behavior by default and its own settings and JSON fields.
- **ompulse** has incomplete RPC and audio/video read support.
- **Ternfusion** has differences in window plugins, the surface renderer and recording formats.
- **Blood MicroVM** lacks the upstream remote checkout flag and memory-preserving migration on its production Linux x86 path.

Each port includes its own license and acknowledgements. Review those terms before redistributing the source or binaries.

## License

The suite index and first-party code in the four ports are available under the [MIT License](LICENSE). Third-party components retain their own licenses.

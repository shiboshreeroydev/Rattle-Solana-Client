# Turbo upgrade (fork of RattleSolana/Rattle-Solana-Client)

Upstream: https://github.com/RattleSolana/Rattle-Solana-Client @ `3527d4f10bc48b5024f413d5d74911910d9c6e9a`, Apache-2.0. All upstream credit and license retained.

## What changed (scripts only)
1. `scripts/port-status.sh`: first line of each `.rt` file is read
   with a bash builtin instead of forking `head -1` per file.
2. `scripts/rust-check.sh`: the `.rt` -> `.rs` transform fans out
   with `xargs -P` across cores, and the check build defaults
   `CARGO_BUILD_JOBS` to `nproc` (caller's value still wins).

## Measured (VM: 4 cores, 7.8 GiB RAM)
| Workload | Before | After |
|---|---|---|
| `scripts/port-status.sh` (96 files) | ~0.19 s | ~0.011 s (**~17x**) |
| `scripts/rust-check.sh` end to end (clean `build/`) | 3.326 s | 2.424 s (**1.37x**) |

Output identity: port-status output byte-identical; rust-check test
results identical (**11 passed / 0 failed** before and after).

## What was NOT changed / limits
- No `client/`, `lib/` or `amm/` Rattle logic touched.
- The real Rattle build was not run: `scripts/setup.sh` +
  `docs/BUILDING.md` require bootstrapping anthropics/rattle
  (x86-64 Linux, 32 GiB RAM, 4-6 hours) and Bazel; this VM has
  7.8 GiB. `rust-check.sh` is upstream's own stock-Rust logic check
  and is explicitly not a proof.

## Reproduce
```sh
bash scripts/port-status.sh
bash scripts/rust-check.sh
```

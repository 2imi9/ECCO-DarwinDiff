# EmuGates: machine-checked core of the emulator gate design

Lean 4 + Mathlib proofs of the deductive core of the parameter-emulator gate design
(gates G-d and G-c of the 0-D box pre-registration). **Work in progress**: this file is
replaced by the full theorem table when the proofs land.

## Build

```bash
curl https://elan.lean-lang.org/elan-init.sh -sSf | sh   # installs elan; the toolchain is pinned by lean-toolchain
```

```bash
cd formal && lake exe cache get && lake build
```

Toolchain: `leanprover/lean4:v4.36.0` (see `lean-toolchain`). Mathlib: tag `v4.36.0`
(exact revisions of all dependencies are pinned in `lake-manifest.json`).

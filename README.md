# ERC-4337 — Account Abstraction (Project 10)


A compact, developer-focused README for the ERC-4337 Account Abstraction project with Paymaster support. Copy the Markdown below from the printed output and place it in your repository `README.md`.


Usage: run `python README.py` to print the Markdown to stdout so you can copy it easily.


## 🚀 Project Summary
A learning project demonstrating a minimal smart-account (ERC4337) implementation and a simple whitelist Paymaster (v0.6 style). The repo contains deployment scripts, signing & submission scripts (with and without a Paymaster), and a full Forge/Foundry test suite that validates validation + execution (`handleOps`).


### Key achievements
- Smart account (ERC4337) implementation
- SimpleWhitelistPaymaster06 (whitelist + deposit/stake lifecycle)
- Scripts to build, sign, and submit `UserOperation06`
- Forked Foundry tests that exercise validation, paymaster flows, and end-to-end `handleOps`


## 📁 Repo layout
- `src/` — Solidity contracts
- `ERC4337.sol` — minimal smart account
- `SimpleWhitelistPaymaster.sol` — paymaster implementation
- `script/` — Foundry scripts
- `DeployERC4337.s.sol`, `DeployPaymaster.s.sol`
- `SendPackedUserOp.s.sol` (no paymaster)
- `SendPackedUserOpViaPaymaster.s.sol` (paymaster path)
- `test/` — Forge tests (e.g. `ERC4337Test.t.sol`)
- `foundry.toml` — Forge config
- `.env` — environment variables (e.g. `PRIVATE_KEY=0x...` for local tests)


## 🛠 Quickstart (local/forked testing)
1. Install Foundry and dependencies (OpenZeppelin, account-abstraction lib, foundry-devops).
2. Add a burner private key in `.env`:
- `PRIVATE_KEY=0xYOUR_PRIVATE_KEY` (use a throwaway key for tests)
3. Adjust `foundry.toml` or use the CLI `--fork-url` flag with an Arbitrum Sepolia RPC.
4. Run tests (forked):
- `forge test -vvvv --fork-url <ARBITRUM_SEPOLIA_RPC>`
5. If you see `vm.sign: no wallets available`, ensure `.env` contains the `0x` prefixed private key and you call `vm.envUint("PRIVATE_KEY")` in scripts.


## 🔁 Scripts
- **SendPackedUserOp.s.sol** — builds a `UserOperation06` without paymaster. Steps:
- compute nonce via `INonceManager06.getNonce`
- compute `userOpHash = EntryPoint.getUserOpHash(userOp)`
- sign digest with `vm.sign`
- submit `entryPoint.handleOps([userOp], beneficiary)`


- **SendPackedUserOpViaPaymaster.s.sol** — same steps but sets `paymasterAndData = abi.encodePacked(paymasterAddress)`. Important: **you must sign the final `userOp` (including `paymasterAndData`)**.


## ✅ Tests & Coverage
Focus areas covered by the Forge tests:
- `validateUserOp` success & failure (signature checks)
- `_payPrefund` and deposit behaviors
- Stake lifecycle: `addStake`, `unlockStake`, `withdrawStake`
- Paymaster logic: `validatePaymasterUserOp`, `postOp`, whitelisting
- End-to-end `handleOps` executing an ERC-20 `approve` via account.execute


**Forge tips**
- Use high gas limits in tests to avoid `AA21 didn't pay prefund` during development.
- Sign the exact `userOp` structure you submit (paymaster field included).
- To measure coverage: `forge coverage --report` after running tests.


## 💡 Paymaster notes (v0.6 semantics)
- `depositTo` increases the **deposit** bucket (used for prefund/gas). Query with `balanceOf(address)`.
- `addStake` increases the **stake** bucket and the `EntryPoint` contract balance; stake is separate from deposit and requires `unlockStake` + delay before `withdrawStake`.
- `paymasterAndData` must be included in the userOp before hashing & signing. Bundlers will call `validatePaymasterUserOp` when this field is set.
- `validatePaymasterUserOp` should return non-zero `validationData` for failures (EntryPoint treats non-zero as validation failure without revert).


## 🐞 Common Gotchas
- **AA21 didn't pay prefund** — insufficient prefund or wrong gas params; ensure paymaster deposit covers prefund or increase gas estimates.
- **AA34 signature error** — signature mismatch. Fix by signing the exact `userOpHash` returned by `EntryPoint.getUserOpHash(userOp)` (do not add extra `toEthSignedMessageHash` unless your account expects it).
- **vm.sign: no wallets available** — `.env` missing `0x` prefix in `PRIVATE_KEY` or absent env var.
- **Out-of-bounds when building arrays** — initialize memory arrays with `new UserOperation06[](1)` or use `ops.push(userOp)` on dynamic storage arrays.


## 🔒 Security reminders
- Paymaster must strictly validate whitelists and only allow funding where intended; bugs can let attackers spend deposits.
- Keep private keys offline for production; use ephemeral burner keys for local testing only.


## 📜 License
MIT — this repo is for learning & demonstration only.
---
lootbox: major
---

# Update Pina to 0.27.0 and reset the ABI baseline

Use Pina 0.27.0 and Pina ABI 0.22.0 for the program, CLI, Surfpool tests and mock programs. This is a breaking pre-release reset: nothing was published, so the ABI 0.21 migration history is archived under `programs/lootbox_program/migrations-archive/abi-0.21/` and replaced by a fresh version-zero baseline.

Generated instructions now carry only their fixed accounts. They no longer take a `pluginAccounts` or `proofAccounts` placeholder, so append Bubblegum proof nodes as remaining accounts. Core asset instructions accept no extra accounts: the program rejects any plugin account. `withBubblegumProofAccounts` and `with_bubblegum_proof_accounts` now append the proof instead of replacing the last account; calling an older copy of either helper on a new instruction drops a real account. The CLI's Core asset commands no longer accept `--plugin-accounts`, and the compressed NFT commands take a repeatable `--proof-account` instead of `--proof-accounts`. The generated CPI crate no longer sends a plugin or proof account for the Core asset, compressed NFT, and prize pool instructions. Its companion helpers append the proof instead: `invoke_with_proof` on the compressed NFT and stranded pool item instructions, and the existing `*PrizePoolItemWithProof` wrappers.

The reserved `Migrate` instruction takes `[payer, systemProgram, ...accounts]`: the payer is always slot 0 and the system program slot 1, and only the state accounts that follow may be in any order. It accepts an optional non-zero `max_steps` byte, and still only validates accounts that are already current.

The program binary shrinks from 438,952 to 398,416 bytes.

# Archived migration history: Pina ABI 0.21

`manifest.json` and `publications.json` here are byte-for-byte copies of the files that lived in `programs/lootbox_program/migrations/` before the move to Pina 0.27.0. Nothing reads them.

Pina 0.27.0 uses migration document format `abiVersion` `"0.22"`. It refuses older documents and ships no converter for them, so the active `migrations/` directory holds a fresh version-zero baseline written by `pina migrations create`.

Dropping the old history is safe only because nothing was ever published: `publications.json` holds no receipts, so no deployed account or client depends on these version numbers. This is a breaking reset under the pre-release policy in [`AGENTS.md`](../../../../AGENTS.md).

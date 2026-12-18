---
lootbox: major
---

# Update Pina to 0.26.1 and remove unused TypeScript codecs

Use Pina 0.26.1 for the program, local CLI, Surfpool tests and mock programs. The Rust workspaces now resolve Pina ABI 0.21.2.

The generated TypeScript client no longer exports unused helpers such as `getPinaPodBoundedStringEncoder` and `getPinaPodBoundedStringDecoder` from `pinaPodCodecs.ts`. Use `getBoxCurveStateDecoder()` to decode box curve accounts. For standalone strings, use a codec that preserves the original UTF-8 byte limit and rejects strings that do not round-trip through UTF-8, including strings with lone surrogates. Account layouts and instruction formats are unchanged.

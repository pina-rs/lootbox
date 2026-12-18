---
lootbox: major
---

# Update Pina to 0.26.1 and remove unused TypeScript codecs

Use Pina 0.26.1 for the program, local CLI, Surfpool tests and mock programs. The Rust workspaces now resolve Pina ABI 0.21.2.

The generated TypeScript client no longer exports unused helpers such as `getPinaPodBoundedStringEncoder` and `getPinaPodBoundedStringDecoder` from `pinaPodCodecs.ts`. Use `getBoxCurveStateDecoder()` to decode box curve accounts. For standalone strings, provide your own codec with the same length bounds. Account layouts and instruction formats are unchanged.

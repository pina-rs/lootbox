import 'package:solana_kit_addresses/solana_kit_addresses.dart';
import 'package:solana_kit_instructions/solana_kit_instructions.dart';

/// Largest proof tail accepted by the on-chain Bubblegum adapter.
const int maxBubblegumProofAccounts = 16;

/// Appends the Bubblegum proof as readonly remaining accounts. Generated
/// instructions carry only their fixed accounts. Empty proofs are valid for
/// full-canopy trees.
Instruction withBubblegumProofAccounts(
  Instruction instruction,
  Iterable<Address> proofAccounts,
) {
  final proof = List<Address>.unmodifiable(proofAccounts);
  if (proof.length > maxBubblegumProofAccounts) {
    throw RangeError.range(
      proof.length,
      0,
      maxBubblegumProofAccounts,
      'proofAccounts',
    );
  }
  return Instruction(
    programAddress: instruction.programAddress,
    accounts: <AccountMeta>[
      ...?instruction.accounts,
      for (final address in proof)
        AccountMeta(address: address, role: AccountRole.readonly),
    ],
    data: instruction.data,
  );
}

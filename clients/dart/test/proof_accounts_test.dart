import 'dart:typed_data';

import 'package:lootbox_program_client/lootbox_program.dart';
import 'package:solana_kit_addresses/solana_kit_addresses.dart';
import 'package:solana_kit_instructions/solana_kit_instructions.dart';
import 'package:test/test.dart';

const program = Address('11111111111111111111111111111111');
const fixed = Address('LootKCMiRgk7jcfJiydzgdjEu4WkPce3WdPwepB8J2E');
const placeholder = Address('7RmhMqtG3kB4JqQKkTQNdMhPDox4ErAoXPiNiPtwJ1hV');

Instruction instruction(List<AccountMeta>? accounts) => Instruction(
  programAddress: program,
  accounts: accounts,
  data: Uint8List.fromList(<int>[1]),
);

void main() {
  test('appends zero or many proof nodes', () {
    const signer = AccountMeta(
      address: fixed,
      role: AccountRole.writableSigner,
    );
    final base = instruction(const <AccountMeta>[signer]);

    expect(
      withBubblegumProofAccounts(base, const <Address>[]).accounts,
      <AccountMeta>[signer],
    );
    final expanded = withBubblegumProofAccounts(base, const <Address>[
      placeholder,
      program,
    ]);
    expect(expanded.accounts, <AccountMeta>[
      signer,
      const AccountMeta(address: placeholder, role: AccountRole.readonly),
      const AccountMeta(address: program, role: AccountRole.readonly),
    ]);
  });

  test('rejects oversized proofs', () {
    expect(
      () => withBubblegumProofAccounts(
        instruction(null),
        List<Address>.filled(maxBubblegumProofAccounts + 1, fixed),
      ),
      throwsRangeError,
    );
  });
}

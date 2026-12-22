// Auto-generated. Do not edit.
// ignore_for_file: type=lint

import 'dart:typed_data';

import 'package:solana_kit_addresses/solana_kit_addresses.dart';
import 'package:solana_kit_instructions/solana_kit_instructions.dart';

import '../programs/lootbox_program.dart' show lootboxProgramProgramAddress;

/// Discriminator reserved by Pina for the framework `Migrate` instruction.
const migrateDiscriminator = 255;

Uint8List getMigrateDiscriminatorBytes() => Uint8List.fromList(const [255]);

/// Creates the framework `Migrate` instruction, which only validates. Lootbox
/// never migrates data or moves lamports here, and it rejects stale accounts,
/// so retrying after it cannot fix a migration version mismatch.
///
/// Accounts are `[payer, systemProgram, ...accounts]`. Slot 0 is always the
/// payer and slot 1 the system program; only the [accounts] tail may be in any
/// order. Each tail entry must be a writable, program-owned Lootbox state
/// account at the current schema version, listed once. Stale and unknown
/// accounts are rejected.
///
/// No rent moves, so omit [payer] to send the program-address placeholder. A
/// supplied payer must be a writable signer. [systemProgram] defaults to the
/// system program, the only address accepted in slot 1. [maxSteps]
/// (`1..=255`) is accepted but applies no steps.
Instruction getMigrateInstruction({
  Address? programAddress,
  Address? payer,
  Address? systemProgram,
  List<Address> accounts = const [],
  int? maxSteps,
}) {
  final resolvedProgram = programAddress ?? lootboxProgramProgramAddress;
  final discriminator = getMigrateDiscriminatorBytes();
  final Uint8List data;
  if (maxSteps == null) {
    data = discriminator;
  } else {
    if (maxSteps < 1 || maxSteps > 255) {
      throw RangeError.range(maxSteps, 1, 255, 'maxSteps');
    }
    data = Uint8List(discriminator.length + 1)
      ..setAll(0, discriminator)
      ..[discriminator.length] = maxSteps;
  }
  return Instruction(
    programAddress: resolvedProgram,
    accounts: <AccountMeta>[
      AccountMeta(
        address: payer ?? resolvedProgram,
        role: payer == null ? AccountRole.readonly : AccountRole.writableSigner,
      ),
      AccountMeta(
        address:
            systemProgram ?? const Address('11111111111111111111111111111111'),
        role: AccountRole.readonly,
      ),
      for (final account in accounts)
        AccountMeta(address: account, role: AccountRole.writable),
    ],
    data: data,
  );
}

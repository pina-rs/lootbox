// Auto-generated. Do not edit.
// ignore_for_file: type=lint

import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:solana_kit_accounts/solana_kit_accounts.dart';
import 'package:solana_kit_addresses/solana_kit_addresses.dart';
import 'package:solana_kit_codecs_core/solana_kit_codecs_core.dart';
import 'package:solana_kit_codecs_data_structures/solana_kit_codecs_data_structures.dart';
import 'package:solana_kit_codecs_numbers/solana_kit_codecs_numbers.dart';
import 'package:solana_kit_errors/solana_kit_errors.dart';

@immutable
class TemplateOpeningState {
  const TemplateOpeningState({
    required this.template,
    required this.boxAuthority,
    required this.beneficiary,
    required this.rentRefund,
    required this.consumerProgram,
    required this.consumerContext,
    required this.randomness,
    required this.sequence,
    required this.seedSlot,
    required this.entropy,
    required this.treasuryRevision,
    required this.eligibleBundleCount,
    required this.status,
    required this.selectedBundle,
    required this.selectedPoolItem,
    required this.selectedPoolAsset,
    required this.hasPoolAssignment,
    required this.claimedMask,
    required this.bump,
  }) : discriminator = 3,
       migrationVersion = 0;

  final int discriminator;
  final int migrationVersion;
  final Address template;
  final Address boxAuthority;
  final Address beneficiary;
  final Address rentRefund;
  final Address consumerProgram;
  final Uint8List consumerContext;
  final Address randomness;
  final BigInt sequence;
  final BigInt seedSlot;
  final Uint8List entropy;
  final BigInt treasuryRevision;
  final int eligibleBundleCount;
  final int status;
  final int selectedBundle;
  final int selectedPoolItem;
  final int selectedPoolAsset;
  final bool hasPoolAssignment;
  final int claimedMask;
  final int bump;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TemplateOpeningState &&
          runtimeType == other.runtimeType &&
          discriminator == other.discriminator &&
          migrationVersion == other.migrationVersion &&
          template == other.template &&
          boxAuthority == other.boxAuthority &&
          beneficiary == other.beneficiary &&
          rentRefund == other.rentRefund &&
          consumerProgram == other.consumerProgram &&
          consumerContext == other.consumerContext &&
          randomness == other.randomness &&
          sequence == other.sequence &&
          seedSlot == other.seedSlot &&
          entropy == other.entropy &&
          treasuryRevision == other.treasuryRevision &&
          eligibleBundleCount == other.eligibleBundleCount &&
          status == other.status &&
          selectedBundle == other.selectedBundle &&
          selectedPoolItem == other.selectedPoolItem &&
          selectedPoolAsset == other.selectedPoolAsset &&
          hasPoolAssignment == other.hasPoolAssignment &&
          claimedMask == other.claimedMask &&
          bump == other.bump;

  @override
  int get hashCode => Object.hashAll([
    discriminator,
    migrationVersion,
    template,
    boxAuthority,
    beneficiary,
    rentRefund,
    consumerProgram,
    consumerContext,
    randomness,
    sequence,
    seedSlot,
    entropy,
    treasuryRevision,
    eligibleBundleCount,
    status,
    selectedBundle,
    selectedPoolItem,
    selectedPoolAsset,
    hasPoolAssignment,
    claimedMask,
    bump,
  ]);

  @override
  String toString() =>
      'TemplateOpeningState(discriminator: $discriminator, migrationVersion: $migrationVersion, template: $template, boxAuthority: $boxAuthority, beneficiary: $beneficiary, rentRefund: $rentRefund, consumerProgram: $consumerProgram, consumerContext: $consumerContext, randomness: $randomness, sequence: $sequence, seedSlot: $seedSlot, entropy: $entropy, treasuryRevision: $treasuryRevision, eligibleBundleCount: $eligibleBundleCount, status: $status, selectedBundle: $selectedBundle, selectedPoolItem: $selectedPoolItem, selectedPoolAsset: $selectedPoolAsset, hasPoolAssignment: $hasPoolAssignment, claimedMask: $claimedMask, bump: $bump)';
}

Encoder<TemplateOpeningState> getTemplateOpeningStateEncoder() {
  final structEncoder = getStructEncoder(<(String, Encoder<Object?>)>[
    ('discriminator', getU8Encoder()),
    ('migrationVersion', getU8Encoder()),
    ('template', getAddressEncoder()),
    ('boxAuthority', getAddressEncoder()),
    ('beneficiary', getAddressEncoder()),
    ('rentRefund', getAddressEncoder()),
    ('consumerProgram', getAddressEncoder()),
    (
      'consumerContext',
      fixEncoderSize(getBytesEncoder(), 32, allowTruncation: false),
    ),
    ('randomness', getAddressEncoder()),
    ('sequence', getU64Encoder()),
    ('seedSlot', getU64Encoder()),
    ('entropy', fixEncoderSize(getBytesEncoder(), 32, allowTruncation: false)),
    ('treasuryRevision', getU64Encoder()),
    ('eligibleBundleCount', getU32Encoder()),
    ('status', getU8Encoder()),
    ('selectedBundle', getU32Encoder()),
    ('selectedPoolItem', getU32Encoder()),
    ('selectedPoolAsset', getU8Encoder()),
    ('hasPoolAssignment', getBooleanEncoder()),
    ('claimedMask', getU8Encoder()),
    ('bump', getU8Encoder()),
  ]);

  return transformEncoder(
    structEncoder,
    (TemplateOpeningState value) => <String, Object?>{
      'discriminator': 3,
      'migrationVersion': 0,
      'template': value.template,
      'boxAuthority': value.boxAuthority,
      'beneficiary': value.beneficiary,
      'rentRefund': value.rentRefund,
      'consumerProgram': value.consumerProgram,
      'consumerContext': value.consumerContext,
      'randomness': value.randomness,
      'sequence': value.sequence,
      'seedSlot': value.seedSlot,
      'entropy': value.entropy,
      'treasuryRevision': value.treasuryRevision,
      'eligibleBundleCount': value.eligibleBundleCount,
      'status': value.status,
      'selectedBundle': value.selectedBundle,
      'selectedPoolItem': value.selectedPoolItem,
      'selectedPoolAsset': value.selectedPoolAsset,
      'hasPoolAssignment': value.hasPoolAssignment,
      'claimedMask': value.claimedMask,
      'bump': value.bump,
    },
  );
}

Decoder<TemplateOpeningState> getTemplateOpeningStateDecoder() {
  final structDecoder = getStructDecoder(<(String, Decoder<Object?>)>[
    ('discriminator', getU8Decoder()),
    ('migrationVersion', getU8Decoder()),
    ('template', getAddressDecoder()),
    ('boxAuthority', getAddressDecoder()),
    ('beneficiary', getAddressDecoder()),
    ('rentRefund', getAddressDecoder()),
    ('consumerProgram', getAddressDecoder()),
    ('consumerContext', fixDecoderSize(getBytesDecoder(), 32)),
    ('randomness', getAddressDecoder()),
    ('sequence', getU64Decoder()),
    ('seedSlot', getU64Decoder()),
    ('entropy', fixDecoderSize(getBytesDecoder(), 32)),
    ('treasuryRevision', getU64Decoder()),
    ('eligibleBundleCount', getU32Decoder()),
    ('status', getU8Decoder()),
    ('selectedBundle', getU32Decoder()),
    ('selectedPoolItem', getU32Decoder()),
    ('selectedPoolAsset', getU8Decoder()),
    ('hasPoolAssignment', getBooleanDecoder()),
    ('claimedMask', getU8Decoder()),
    ('bump', getU8Decoder()),
  ]);

  Never throwInvalidByteLength(int expected, int bytesLength) {
    throw SolanaError(SolanaErrorCode.codecsInvalidByteLength, {
      'codecDescription': 'templateOpeningState account decoder',
      'expected': expected,
      'bytesLength': bytesLength,
    });
  }

  (TemplateOpeningState, int) readTopLevel(Uint8List bytes, int offset) {
    getConstantDecoder(getU8Encoder().encode(3)).read(bytes, offset + 0);
    final (storedMigrationVersion, _) = getU8Decoder().read(bytes, offset + 1);
    if (storedMigrationVersion != 0) {
      throw StateError(
        storedMigrationVersion < 0
            ? 'migration version mismatch: expected 0, received $storedMigrationVersion (the data predates this client; migrate it by sending a transaction to the program, or decode it with a client generated from an older IDL)'
            : 'migration version mismatch: expected 0, received $storedMigrationVersion (the data was written by a newer program; upgrade this client)',
      );
    }
    final (map, newOffset) = structDecoder.read(bytes, offset);

    return (
      TemplateOpeningState(
        template: map['template']! as Address,
        boxAuthority: map['boxAuthority']! as Address,
        beneficiary: map['beneficiary']! as Address,
        rentRefund: map['rentRefund']! as Address,
        consumerProgram: map['consumerProgram']! as Address,
        consumerContext: map['consumerContext']! as Uint8List,
        randomness: map['randomness']! as Address,
        sequence: map['sequence']! as BigInt,
        seedSlot: map['seedSlot']! as BigInt,
        entropy: map['entropy']! as Uint8List,
        treasuryRevision: map['treasuryRevision']! as BigInt,
        eligibleBundleCount: map['eligibleBundleCount']! as int,
        status: map['status']! as int,
        selectedBundle: map['selectedBundle']! as int,
        selectedPoolItem: map['selectedPoolItem']! as int,
        selectedPoolAsset: map['selectedPoolAsset']! as int,
        hasPoolAssignment: map['hasPoolAssignment']! as bool,
        claimedMask: map['claimedMask']! as int,
        bump: map['bump']! as int,
      ),
      newOffset,
    );
  }

  return switch (structDecoder) {
    FixedSizeDecoder<Map<String, Object?>>() =>
      FixedSizeDecoder<TemplateOpeningState>(
        fixedSize: structDecoder.fixedSize,
        read: (bytes, offset) {
          final bytesLength = bytes.length - offset;
          if (bytesLength < structDecoder.fixedSize) {
            throwInvalidByteLength(structDecoder.fixedSize, bytesLength);
          }
          return readTopLevel(bytes, offset);
        },
      ),
    VariableSizeDecoder<Map<String, Object?>>() =>
      VariableSizeDecoder<TemplateOpeningState>(
        read: readTopLevel,
        maxSize: structDecoder.maxSize,
      ),
  };
}

Codec<TemplateOpeningState, TemplateOpeningState>
getTemplateOpeningStateCodec() {
  return combineCodec(
    getTemplateOpeningStateEncoder(),
    getTemplateOpeningStateDecoder(),
  );
}

Account<TemplateOpeningState> decodeTemplateOpeningState(
  EncodedAccount encodedAccount,
) {
  return decodeAccount(encodedAccount, getTemplateOpeningStateDecoder());
}

/// The account schema version this client was generated from.
const int templateOpeningStateMigrationVersion = 0;

/// Cheap envelope check for fetched `TemplateOpeningState` bytes: returns true only when
/// the bytes carry this account's discriminator and a migration version older
/// than this client's schema. Lootbox cannot upgrade such an account:
/// [getMigrateInstruction] only validates current accounts and rejects stale
/// ones. Decoding reports every other mismatch.
bool templateOpeningStateNeedsMigration(List<int> data) {
  if (data.length < 2) {
    return false;
  }
  if (data[0] != 3) {
    return false;
  }
  return data[1] < 0;
}

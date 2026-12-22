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
class BundleState {
  const BundleState({
    required this.template,
    required this.quantity,
    required this.rentReserve,
    required this.mints,
    required this.commitments,
    required this.amounts,
    required this.claimed,
    required this.kinds,
    required this.decimals,
    required this.activatedRevision,
    required this.index,
    required this.assetCount,
    required this.fundedAssets,
    required this.reclaimedMask,
    required this.status,
    required this.bump,
  }) : discriminator = 2,
       migrationVersion = 0;

  final int discriminator;
  final int migrationVersion;
  final Address template;
  final BigInt quantity;
  final BigInt rentReserve;
  final Uint8List mints;
  final Uint8List commitments;
  final Uint8List amounts;
  final Uint8List claimed;
  final Uint8List kinds;
  final Uint8List decimals;
  final BigInt activatedRevision;
  final int index;
  final int assetCount;
  final int fundedAssets;
  final int reclaimedMask;
  final int status;
  final int bump;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BundleState &&
          runtimeType == other.runtimeType &&
          discriminator == other.discriminator &&
          migrationVersion == other.migrationVersion &&
          template == other.template &&
          quantity == other.quantity &&
          rentReserve == other.rentReserve &&
          mints == other.mints &&
          commitments == other.commitments &&
          amounts == other.amounts &&
          claimed == other.claimed &&
          kinds == other.kinds &&
          decimals == other.decimals &&
          activatedRevision == other.activatedRevision &&
          index == other.index &&
          assetCount == other.assetCount &&
          fundedAssets == other.fundedAssets &&
          reclaimedMask == other.reclaimedMask &&
          status == other.status &&
          bump == other.bump;

  @override
  int get hashCode => Object.hash(
    discriminator,
    migrationVersion,
    template,
    quantity,
    rentReserve,
    mints,
    commitments,
    amounts,
    claimed,
    kinds,
    decimals,
    activatedRevision,
    index,
    assetCount,
    fundedAssets,
    reclaimedMask,
    status,
    bump,
  );

  @override
  String toString() =>
      'BundleState(discriminator: $discriminator, migrationVersion: $migrationVersion, template: $template, quantity: $quantity, rentReserve: $rentReserve, mints: $mints, commitments: $commitments, amounts: $amounts, claimed: $claimed, kinds: $kinds, decimals: $decimals, activatedRevision: $activatedRevision, index: $index, assetCount: $assetCount, fundedAssets: $fundedAssets, reclaimedMask: $reclaimedMask, status: $status, bump: $bump)';
}

Encoder<BundleState> getBundleStateEncoder() {
  final structEncoder = getStructEncoder(<(String, Encoder<Object?>)>[
    ('discriminator', getU8Encoder()),
    ('migrationVersion', getU8Encoder()),
    ('template', getAddressEncoder()),
    ('quantity', getU64Encoder()),
    ('rentReserve', getU64Encoder()),
    ('mints', fixEncoderSize(getBytesEncoder(), 128, allowTruncation: false)),
    (
      'commitments',
      fixEncoderSize(getBytesEncoder(), 128, allowTruncation: false),
    ),
    ('amounts', fixEncoderSize(getBytesEncoder(), 32, allowTruncation: false)),
    ('claimed', fixEncoderSize(getBytesEncoder(), 32, allowTruncation: false)),
    ('kinds', fixEncoderSize(getBytesEncoder(), 4, allowTruncation: false)),
    ('decimals', fixEncoderSize(getBytesEncoder(), 4, allowTruncation: false)),
    ('activatedRevision', getU64Encoder()),
    ('index', getU32Encoder()),
    ('assetCount', getU8Encoder()),
    ('fundedAssets', getU8Encoder()),
    ('reclaimedMask', getU8Encoder()),
    ('status', getU8Encoder()),
    ('bump', getU8Encoder()),
  ]);

  return transformEncoder(
    structEncoder,
    (BundleState value) => <String, Object?>{
      'discriminator': 2,
      'migrationVersion': 0,
      'template': value.template,
      'quantity': value.quantity,
      'rentReserve': value.rentReserve,
      'mints': value.mints,
      'commitments': value.commitments,
      'amounts': value.amounts,
      'claimed': value.claimed,
      'kinds': value.kinds,
      'decimals': value.decimals,
      'activatedRevision': value.activatedRevision,
      'index': value.index,
      'assetCount': value.assetCount,
      'fundedAssets': value.fundedAssets,
      'reclaimedMask': value.reclaimedMask,
      'status': value.status,
      'bump': value.bump,
    },
  );
}

Decoder<BundleState> getBundleStateDecoder() {
  final structDecoder = getStructDecoder(<(String, Decoder<Object?>)>[
    ('discriminator', getU8Decoder()),
    ('migrationVersion', getU8Decoder()),
    ('template', getAddressDecoder()),
    ('quantity', getU64Decoder()),
    ('rentReserve', getU64Decoder()),
    ('mints', fixDecoderSize(getBytesDecoder(), 128)),
    ('commitments', fixDecoderSize(getBytesDecoder(), 128)),
    ('amounts', fixDecoderSize(getBytesDecoder(), 32)),
    ('claimed', fixDecoderSize(getBytesDecoder(), 32)),
    ('kinds', fixDecoderSize(getBytesDecoder(), 4)),
    ('decimals', fixDecoderSize(getBytesDecoder(), 4)),
    ('activatedRevision', getU64Decoder()),
    ('index', getU32Decoder()),
    ('assetCount', getU8Decoder()),
    ('fundedAssets', getU8Decoder()),
    ('reclaimedMask', getU8Decoder()),
    ('status', getU8Decoder()),
    ('bump', getU8Decoder()),
  ]);

  Never throwInvalidByteLength(int expected, int bytesLength) {
    throw SolanaError(SolanaErrorCode.codecsInvalidByteLength, {
      'codecDescription': 'bundleState account decoder',
      'expected': expected,
      'bytesLength': bytesLength,
    });
  }

  (BundleState, int) readTopLevel(Uint8List bytes, int offset) {
    getConstantDecoder(getU8Encoder().encode(2)).read(bytes, offset + 0);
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
      BundleState(
        template: map['template']! as Address,
        quantity: map['quantity']! as BigInt,
        rentReserve: map['rentReserve']! as BigInt,
        mints: map['mints']! as Uint8List,
        commitments: map['commitments']! as Uint8List,
        amounts: map['amounts']! as Uint8List,
        claimed: map['claimed']! as Uint8List,
        kinds: map['kinds']! as Uint8List,
        decimals: map['decimals']! as Uint8List,
        activatedRevision: map['activatedRevision']! as BigInt,
        index: map['index']! as int,
        assetCount: map['assetCount']! as int,
        fundedAssets: map['fundedAssets']! as int,
        reclaimedMask: map['reclaimedMask']! as int,
        status: map['status']! as int,
        bump: map['bump']! as int,
      ),
      newOffset,
    );
  }

  return switch (structDecoder) {
    FixedSizeDecoder<Map<String, Object?>>() => FixedSizeDecoder<BundleState>(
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
      VariableSizeDecoder<BundleState>(
        read: readTopLevel,
        maxSize: structDecoder.maxSize,
      ),
  };
}

Codec<BundleState, BundleState> getBundleStateCodec() {
  return combineCodec(getBundleStateEncoder(), getBundleStateDecoder());
}

Account<BundleState> decodeBundleState(EncodedAccount encodedAccount) {
  return decodeAccount(encodedAccount, getBundleStateDecoder());
}

/// The account schema version this client was generated from.
const int bundleStateMigrationVersion = 0;

/// Cheap envelope check for fetched `BundleState` bytes: returns true only when
/// the bytes carry this account's discriminator and a migration version older
/// than this client's schema. Lootbox cannot upgrade such an account:
/// [getMigrateInstruction] only validates current accounts and rejects stale
/// ones. Decoding reports every other mismatch.
bool bundleStateNeedsMigration(List<int> data) {
  if (data.length < 2) {
    return false;
  }
  if (data[0] != 2) {
    return false;
  }
  return data[1] < 0;
}

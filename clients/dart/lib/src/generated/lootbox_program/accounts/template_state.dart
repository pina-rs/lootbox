// Auto-generated. Do not edit.
// ignore_for_file: type=lint

import '../pina_pod_codecs.dart';

import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:solana_kit_accounts/solana_kit_accounts.dart';
import 'package:solana_kit_addresses/solana_kit_addresses.dart';
import 'package:solana_kit_codecs_core/solana_kit_codecs_core.dart';
import 'package:solana_kit_codecs_data_structures/solana_kit_codecs_data_structures.dart';
import 'package:solana_kit_codecs_numbers/solana_kit_codecs_numbers.dart';
import 'package:solana_kit_errors/solana_kit_errors.dart';

@immutable
class TemplateState {
  const TemplateState({
    required this.authority,
    required this.boxMint,
    required this.oracleProgram,
    required this.oracleQueue,
    required this.id,
    required this.opensAt,
    required this.lockedAt,
    required this.totalBundles,
    required this.totalMinted,
    required this.remainingBundles,
    required this.pendingOpenings,
    required this.nextRequest,
    required this.nextAllocation,
    required this.revision,
    required this.manifestAccumulator,
    required this.manifestHash,
    required this.settlementBountyLamports,
    required this.resultReceiptRentLamports,
    required this.remainingResultReceipts,
    required this.remainingSettlementBounties,
    required this.name,
    required this.uri,
    required this.bundleCount,
    required this.status,
    required this.resultReceiptsEnabled,
    required this.bump,
    required this.serviceVaultBump,
    required this.remaining,
  }) : discriminator = 1,
       migrationVersion = 0;

  final int discriminator;
  final int migrationVersion;
  final Address authority;
  final Address boxMint;
  final Address oracleProgram;
  final Address oracleQueue;
  final BigInt id;
  final BigInt opensAt;
  final BigInt lockedAt;
  final BigInt totalBundles;
  final BigInt totalMinted;
  final BigInt remainingBundles;
  final BigInt pendingOpenings;
  final BigInt nextRequest;
  final BigInt nextAllocation;
  final BigInt revision;
  final Uint8List manifestAccumulator;
  final Uint8List manifestHash;
  final BigInt settlementBountyLamports;
  final BigInt resultReceiptRentLamports;
  final BigInt remainingResultReceipts;
  final BigInt remainingSettlementBounties;
  final Uint8List name;
  final Uint8List uri;
  final int bundleCount;
  final int status;
  final bool resultReceiptsEnabled;
  final int bump;
  final int serviceVaultBump;
  final List<BigInt> remaining;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TemplateState &&
          runtimeType == other.runtimeType &&
          discriminator == other.discriminator &&
          migrationVersion == other.migrationVersion &&
          authority == other.authority &&
          boxMint == other.boxMint &&
          oracleProgram == other.oracleProgram &&
          oracleQueue == other.oracleQueue &&
          id == other.id &&
          opensAt == other.opensAt &&
          lockedAt == other.lockedAt &&
          totalBundles == other.totalBundles &&
          totalMinted == other.totalMinted &&
          remainingBundles == other.remainingBundles &&
          pendingOpenings == other.pendingOpenings &&
          nextRequest == other.nextRequest &&
          nextAllocation == other.nextAllocation &&
          revision == other.revision &&
          manifestAccumulator == other.manifestAccumulator &&
          manifestHash == other.manifestHash &&
          settlementBountyLamports == other.settlementBountyLamports &&
          resultReceiptRentLamports == other.resultReceiptRentLamports &&
          remainingResultReceipts == other.remainingResultReceipts &&
          remainingSettlementBounties == other.remainingSettlementBounties &&
          name == other.name &&
          uri == other.uri &&
          bundleCount == other.bundleCount &&
          status == other.status &&
          resultReceiptsEnabled == other.resultReceiptsEnabled &&
          bump == other.bump &&
          serviceVaultBump == other.serviceVaultBump &&
          remaining == other.remaining;

  @override
  int get hashCode => Object.hashAll([
    discriminator,
    migrationVersion,
    authority,
    boxMint,
    oracleProgram,
    oracleQueue,
    id,
    opensAt,
    lockedAt,
    totalBundles,
    totalMinted,
    remainingBundles,
    pendingOpenings,
    nextRequest,
    nextAllocation,
    revision,
    manifestAccumulator,
    manifestHash,
    settlementBountyLamports,
    resultReceiptRentLamports,
    remainingResultReceipts,
    remainingSettlementBounties,
    name,
    uri,
    bundleCount,
    status,
    resultReceiptsEnabled,
    bump,
    serviceVaultBump,
    remaining,
  ]);

  @override
  String toString() =>
      'TemplateState(discriminator: $discriminator, migrationVersion: $migrationVersion, authority: $authority, boxMint: $boxMint, oracleProgram: $oracleProgram, oracleQueue: $oracleQueue, id: $id, opensAt: $opensAt, lockedAt: $lockedAt, totalBundles: $totalBundles, totalMinted: $totalMinted, remainingBundles: $remainingBundles, pendingOpenings: $pendingOpenings, nextRequest: $nextRequest, nextAllocation: $nextAllocation, revision: $revision, manifestAccumulator: $manifestAccumulator, manifestHash: $manifestHash, settlementBountyLamports: $settlementBountyLamports, resultReceiptRentLamports: $resultReceiptRentLamports, remainingResultReceipts: $remainingResultReceipts, remainingSettlementBounties: $remainingSettlementBounties, name: $name, uri: $uri, bundleCount: $bundleCount, status: $status, resultReceiptsEnabled: $resultReceiptsEnabled, bump: $bump, serviceVaultBump: $serviceVaultBump, remaining: $remaining)';
}

Encoder<TemplateState> getTemplateStateEncoder() {
  final structEncoder = getStructEncoder(<(String, Encoder<Object?>)>[
    ('discriminator', getU8Encoder()),
    ('migrationVersion', getU8Encoder()),
    ('authority', getAddressEncoder()),
    ('boxMint', getAddressEncoder()),
    ('oracleProgram', getAddressEncoder()),
    ('oracleQueue', getAddressEncoder()),
    ('id', getU64Encoder()),
    ('opensAt', getI64Encoder()),
    ('lockedAt', getI64Encoder()),
    ('totalBundles', getU64Encoder()),
    ('totalMinted', getU64Encoder()),
    ('remainingBundles', getU64Encoder()),
    ('pendingOpenings', getU64Encoder()),
    ('nextRequest', getU64Encoder()),
    ('nextAllocation', getU64Encoder()),
    ('revision', getU64Encoder()),
    (
      'manifestAccumulator',
      fixEncoderSize(getBytesEncoder(), 32, allowTruncation: false),
    ),
    (
      'manifestHash',
      fixEncoderSize(getBytesEncoder(), 32, allowTruncation: false),
    ),
    ('settlementBountyLamports', getU64Encoder()),
    ('resultReceiptRentLamports', getU64Encoder()),
    ('remainingResultReceipts', getU64Encoder()),
    ('remainingSettlementBounties', getU64Encoder()),
    ('name', fixEncoderSize(getBytesEncoder(), 32, allowTruncation: false)),
    ('uri', fixEncoderSize(getBytesEncoder(), 200, allowTruncation: false)),
    ('bundleCount', getU32Encoder()),
    ('status', getU8Encoder()),
    ('resultReceiptsEnabled', getBooleanEncoder()),
    ('bump', getU8Encoder()),
    ('serviceVaultBump', getU8Encoder()),
    (
      'remaining',
      getPinaPodBoundedArrayEncoder(
        getArrayEncoder(
          transformEncoder(getU64Encoder(), (BigInt value) => value),
          size: PrefixedArraySize(getU16Encoder()),
        ),
        1024,
      ),
    ),
  ]);

  return transformEncoder(
    structEncoder,
    (TemplateState value) => <String, Object?>{
      'discriminator': 1,
      'migrationVersion': 0,
      'authority': value.authority,
      'boxMint': value.boxMint,
      'oracleProgram': value.oracleProgram,
      'oracleQueue': value.oracleQueue,
      'id': value.id,
      'opensAt': value.opensAt,
      'lockedAt': value.lockedAt,
      'totalBundles': value.totalBundles,
      'totalMinted': value.totalMinted,
      'remainingBundles': value.remainingBundles,
      'pendingOpenings': value.pendingOpenings,
      'nextRequest': value.nextRequest,
      'nextAllocation': value.nextAllocation,
      'revision': value.revision,
      'manifestAccumulator': value.manifestAccumulator,
      'manifestHash': value.manifestHash,
      'settlementBountyLamports': value.settlementBountyLamports,
      'resultReceiptRentLamports': value.resultReceiptRentLamports,
      'remainingResultReceipts': value.remainingResultReceipts,
      'remainingSettlementBounties': value.remainingSettlementBounties,
      'name': value.name,
      'uri': value.uri,
      'bundleCount': value.bundleCount,
      'status': value.status,
      'resultReceiptsEnabled': value.resultReceiptsEnabled,
      'bump': value.bump,
      'serviceVaultBump': value.serviceVaultBump,
      'remaining': value.remaining,
    },
  );
}

Decoder<TemplateState> getTemplateStateDecoder() {
  final structDecoder = getStructDecoder(<(String, Decoder<Object?>)>[
    ('discriminator', getU8Decoder()),
    ('migrationVersion', getU8Decoder()),
    ('authority', getAddressDecoder()),
    ('boxMint', getAddressDecoder()),
    ('oracleProgram', getAddressDecoder()),
    ('oracleQueue', getAddressDecoder()),
    ('id', getU64Decoder()),
    ('opensAt', getI64Decoder()),
    ('lockedAt', getI64Decoder()),
    ('totalBundles', getU64Decoder()),
    ('totalMinted', getU64Decoder()),
    ('remainingBundles', getU64Decoder()),
    ('pendingOpenings', getU64Decoder()),
    ('nextRequest', getU64Decoder()),
    ('nextAllocation', getU64Decoder()),
    ('revision', getU64Decoder()),
    ('manifestAccumulator', fixDecoderSize(getBytesDecoder(), 32)),
    ('manifestHash', fixDecoderSize(getBytesDecoder(), 32)),
    ('settlementBountyLamports', getU64Decoder()),
    ('resultReceiptRentLamports', getU64Decoder()),
    ('remainingResultReceipts', getU64Decoder()),
    ('remainingSettlementBounties', getU64Decoder()),
    ('name', fixDecoderSize(getBytesDecoder(), 32)),
    ('uri', fixDecoderSize(getBytesDecoder(), 200)),
    ('bundleCount', getU32Decoder()),
    ('status', getU8Decoder()),
    ('resultReceiptsEnabled', getBooleanDecoder()),
    ('bump', getU8Decoder()),
    ('serviceVaultBump', getU8Decoder()),
    (
      'remaining',
      getPinaPodBoundedArrayDecoder(
        getArrayDecoder(
          getU64Decoder(),
          size: PrefixedArraySize(getU16Decoder()),
        ),
        getPinaPodBoundedCountDecoder(getU16Decoder(), 1024),
        1024,
      ),
    ),
  ]);

  Never throwInvalidByteLength(int expected, int bytesLength) {
    throw SolanaError(SolanaErrorCode.codecsInvalidByteLength, {
      'codecDescription': 'templateState account decoder',
      'expected': expected,
      'bytesLength': bytesLength,
    });
  }

  (TemplateState, int) readTopLevel(Uint8List bytes, int offset) {
    getConstantDecoder(getU8Encoder().encode(1)).read(bytes, offset + 0);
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
      TemplateState(
        authority: map['authority']! as Address,
        boxMint: map['boxMint']! as Address,
        oracleProgram: map['oracleProgram']! as Address,
        oracleQueue: map['oracleQueue']! as Address,
        id: map['id']! as BigInt,
        opensAt: map['opensAt']! as BigInt,
        lockedAt: map['lockedAt']! as BigInt,
        totalBundles: map['totalBundles']! as BigInt,
        totalMinted: map['totalMinted']! as BigInt,
        remainingBundles: map['remainingBundles']! as BigInt,
        pendingOpenings: map['pendingOpenings']! as BigInt,
        nextRequest: map['nextRequest']! as BigInt,
        nextAllocation: map['nextAllocation']! as BigInt,
        revision: map['revision']! as BigInt,
        manifestAccumulator: map['manifestAccumulator']! as Uint8List,
        manifestHash: map['manifestHash']! as Uint8List,
        settlementBountyLamports: map['settlementBountyLamports']! as BigInt,
        resultReceiptRentLamports: map['resultReceiptRentLamports']! as BigInt,
        remainingResultReceipts: map['remainingResultReceipts']! as BigInt,
        remainingSettlementBounties:
            map['remainingSettlementBounties']! as BigInt,
        name: map['name']! as Uint8List,
        uri: map['uri']! as Uint8List,
        bundleCount: map['bundleCount']! as int,
        status: map['status']! as int,
        resultReceiptsEnabled: map['resultReceiptsEnabled']! as bool,
        bump: map['bump']! as int,
        serviceVaultBump: map['serviceVaultBump']! as int,
        remaining: map['remaining']! as List<BigInt>,
      ),
      newOffset,
    );
  }

  return switch (structDecoder) {
    FixedSizeDecoder<Map<String, Object?>>() => FixedSizeDecoder<TemplateState>(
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
      VariableSizeDecoder<TemplateState>(
        read: readTopLevel,
        maxSize: structDecoder.maxSize,
      ),
  };
}

Codec<TemplateState, TemplateState> getTemplateStateCodec() {
  return combineCodec(getTemplateStateEncoder(), getTemplateStateDecoder());
}

Account<TemplateState> decodeTemplateState(EncodedAccount encodedAccount) {
  return decodeAccount(encodedAccount, getTemplateStateDecoder());
}

/// The account schema version this client was generated from.
const int templateStateMigrationVersion = 0;

/// Cheap envelope check for fetched `TemplateState` bytes: returns true only when
/// the bytes carry this account's discriminator and a migration version older
/// than this client's schema. Lootbox cannot upgrade such an account:
/// [getMigrateInstruction] only validates current accounts and rejects stale
/// ones. Decoding reports every other mismatch.
bool templateStateNeedsMigration(List<int> data) {
  if (data.length < 2) {
    return false;
  }
  if (data[0] != 1) {
    return false;
  }
  return data[1] < 0;
}

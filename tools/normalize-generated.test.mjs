import assert from "node:assert/strict";
import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";
import {
	assertWorkspaceVersions,
	normalizeDartHashes,
	normalizeDartManifest,
	normalizeMigrationDocs,
	normalizeRustEventProjectionTests,
	normalizeRustManifest,
	normalizeRustVersionEnvelopeGuards,
	normalizeRustVersionEnvelopeTests,
	normalizeTypeScriptEventVersionReads,
	normalizeTypeScriptTypeArguments,
	sdkKitRange,
} from "./normalize-generated.mjs";

test("requires every handwritten client to use the workspace version", () => {
	const cargo = '[workspace.package]\nversion = "0.0.1-alpha.0"\n';
	const dart = "name: lootbox\nversion: 0.0.1-alpha.0\n";
	assert.doesNotThrow(() =>
		assertWorkspaceVersions("0.0.1-alpha.0", cargo, dart)
	);
	assert.throws(
		() => assertWorkspaceVersions("0.0.2-alpha.0", cargo, dart),
		/Client versions must match/,
	);
});

test("normalizes oversized generated hash calls reproducibly", () => {
	const fields = Array.from({ length: 22 }, (_, index) => `field${index}`).join(
		",\n",
	);
	const output = normalizeDartHashes(`Object.hash(${fields},)`);
	assert.equal(output, `Object.hashAll([${fields},])`);
	assert.equal(normalizeDartHashes(output), output);
	assert.equal(normalizeDartHashes("Object.hash(a, b)"), "Object.hash(a, b)");
});

test("normalizes publish manifests idempotently", () => {
	const rust =
		'[package]\nversion = "0.0.0"\nedition = "2021"\npublish = false\n\n[dependencies]\n';
	const normalizedRust = normalizeRustManifest(rust);
	assert.equal(normalizeRustManifest(normalizedRust), normalizedRust);
	assert.match(normalizedRust, /version\.workspace = true/);
	assert.match(normalizedRust, /name = "lootbox_program_client"/);
	assert.match(normalizedRust, /publish = false/);

	const dart =
		"name: generated\ndescription: Generated\nversion: 0.0.0\npublish_to: none\n\nenvironment:\n";
	const normalizedDart = normalizeDartManifest(dart, "0.0.1-alpha.0");
	assert.equal(
		normalizeDartManifest(normalizedDart, "0.0.1-alpha.0"),
		normalizedDart,
	);
	assert.match(
		normalizedDart,
		/repository: https:\/\/github\.com\/pina-rs\/lootbox\/tree\/main\/clients\/dart/,
	);
	assert.match(normalizedDart, /name: lootbox_program_client/);
	assert.match(normalizedDart, /publish_to: none/);
});

test("replaces stale Dart repository metadata", () => {
	const dart =
		"name: generated\ndescription: Generated\nversion: 0.0.0\nrepository: https://example.com/stale\n";
	const normalized = normalizeDartManifest(dart, "0.0.1-alpha.0");
	assert.match(
		normalized,
		/repository: https:\/\/github\.com\/pina-rs\/lootbox\/tree\/main\/clients\/dart/,
	);
	assert.doesNotMatch(normalized, /example\.com\/stale/);
});

const V0_ENVELOPE_TEST = `pub const VAULT_STATE_MIGRATION_VERSION: u8 = 0u8;

#[cfg(test)]
mod vault_state_version_error_tests {
	use super::*;

	fn envelope(version: u8) -> Vec<u8> {
		let mut data = vec![0_u8; core::mem::size_of::<VaultStateZc>()];
		data[..1].copy_from_slice(&[2]);
		data[1..2].copy_from_slice(&version.to_le_bytes());
		data
	}

	#[test]
	fn stale_and_future_versions_are_distinguishable() {
		let error = VaultState::try_from_bytes(&envelope(0 as u8)).err().expect("a stale envelope must fail");
		assert_eq!(error, VaultStateVersionError::Stale { stored: 0 });
		assert_eq!(VaultStateVersionError::Stale { stored: 0 }.to_string(), "migration version mismatch: expected 0, received 0 (the data predates this client; migrate it by sending a transaction to the program, or decode it with a client generated from an older IDL)");
		let error = VaultState::try_from_bytes(&envelope(1 as u8)).err().expect("a future envelope must fail");
		assert_eq!(error, VaultStateVersionError::Future { stored: 1 });
		assert!(VaultState::try_from_bytes(&envelope(0 as u8)).is_ok(), "the current version must decode",);
	}
}
`;

test("drops impossible stale assertions from v0 version-envelope tests", () => {
	const normalized = normalizeRustVersionEnvelopeTests(V0_ENVELOPE_TEST);
	assert.match(
		normalized,
		/expect\("a future envelope must fail"\)/,
		"keeps the future-path assertions",
	);
	assert.match(
		normalized,
		/the current version must decode/,
		"keeps the current-version assertion",
	);
	assert.equal(
		normalizeRustVersionEnvelopeTests(normalized),
		normalized,
		"idempotent",
	);
	assert.doesNotMatch(normalized, /a stale envelope must fail/);
	assert.doesNotMatch(normalized, /::Stale \{ stored: 0 \}/);
});

test("keeps stale assertions for contracts above the initial version", () => {
	const advanced = `pub const TEMPLATE_STATE_MIGRATION_VERSION: u8 = 2u8;

#[cfg(test)]
mod template_state_version_error_tests {
	#[test]
	fn stale_and_future_versions_are_distinguishable() {
		let error = TemplateState::try_from_bytes(&envelope(1_u8)).err().expect("a stale envelope must fail");
		assert_eq!(error, TemplateStateVersionError::Stale { stored: 1 });
		let error = TemplateState::try_from_bytes(&envelope(3_u8)).err().expect("a future envelope must fail");
		assert!(TemplateState::try_from_bytes(&envelope(2_u8)).is_ok(), "the current version must decode",);
	}
}
`;
	assert.equal(
		normalizeRustVersionEnvelopeTests(advanced),
		advanced,
		"untouched",
	);
});

test("drops the unreachable stale guard for v0 contracts", () => {
	const source = `pub const VAULT_STATE_MIGRATION_VERSION: u8 = 0u8;

pub fn vault_state_needs_migration(data: &[u8]) -> bool {
	data.len() >= 2
			&& data[0] == 2
			&& {
				let mut version = [0_u8; 8];
				version[..1]
					.copy_from_slice(&data[1..2]);
						 u64::from_le_bytes(version) < 0
			}
}
`;
	const normalized = normalizeRustVersionEnvelopeGuards(source);
	assert.match(
		normalized,
		/pub fn vault_state_needs_migration\(_data: &\[u8\]\) -> bool \{\n\tfalse\n\}/,
		"the helper becomes a constant false for v0 contracts",
	);
	assert.equal(
		normalizeRustVersionEnvelopeGuards(normalized),
		normalized,
		"idempotent",
	);

	const advanced = source.replace(
		"MIGRATION_VERSION: u8 = 0u8;",
		"MIGRATION_VERSION: u8 = 2u8;",
	);
	assert.equal(
		normalizeRustVersionEnvelopeGuards(advanced),
		advanced,
		"untouched",
	);
});

test("drops trailing commas before closing type-argument brackets", () => {
	const source =
		"export function getMigrateInstruction<\n\tA extends string = string,\n\tB extends string = string,\n>(";
	assert.equal(
		normalizeTypeScriptTypeArguments(
			"input: MigrateInput<\n\tA,\n\tB,\n>",
		),
		"input: MigrateInput<\n\tA,\n\tB\n>",
	);
	assert.equal(
		normalizeTypeScriptTypeArguments(source),
		source.replace(",\n>", "\n>"),
	);
	assert.equal(
		normalizeTypeScriptTypeArguments("MigrateInput<\n\tA\n>"),
		"MigrateInput<\n\tA\n>",
		"untouched when no trailing comma",
	);
});

test("pins the generated client to the SDK's Kit range", () => {
	const root = mkdtempSync(join(tmpdir(), "lootbox-kit-range-"));
	mkdirSync(join(root, "sdks/typescript"), { recursive: true });
	const manifest = join(root, "sdks/typescript/package.json");
	writeFileSync(
		manifest,
		JSON.stringify({ dependencies: { "@solana/kit": "^8.3.0" } }),
	);
	assert.equal(sdkKitRange(root), "^8.3.0");
	writeFileSync(manifest, JSON.stringify({ dependencies: {} }));
	assert.throws(() => sdkKitRange(root), /must depend on @solana\/kit/);
});

test("rewrites generated event projection failures to expect_err", () => {
	const source =
		'\t\tlet error = Event::project_from_bytes(&record(future, &[]))\n\t\t\t.err()\n\t\t\t.expect("a future version must fail");\n';
	const normalized = normalizeRustEventProjectionTests(source);
	assert.equal(
		normalized,
		'\t\tlet error = Event::project_from_bytes(&record(future, &[]))\n\t\t\t.expect_err("a future version must fail");\n',
	);
	assert.equal(
		normalizeRustEventProjectionTests(normalized),
		normalized,
		"idempotent",
	);
});

test("guards generated event version reads for strict indexed access", () => {
	const source =
		"\tconst sourceVersion = bytes[1];\n\tif (sourceVersion === 0) {\n";
	const normalized = normalizeTypeScriptEventVersionReads(source);
	assert.equal(
		normalized,
		'\tconst sourceVersion = bytes[1];\n\tif (sourceVersion === undefined) {\n\t\tthrow new RangeError("the event envelope has no version byte");\n\t}\n\tif (sourceVersion === 0) {\n',
	);
	assert.equal(
		normalizeTypeScriptEventVersionReads(normalized),
		normalized,
		"idempotent",
	);
});

function assertMigrationDocsRewritten(source, expected) {
	const normalized = normalizeMigrationDocs(source);
	assert.equal(normalized, expected);
	assert.equal(normalizeMigrationDocs(normalized), normalized, "idempotent");
}

test("rewrites Migrate docs without touching code or indentation", () => {
	assertMigrationDocsRewritten(
		`/// Accounts and optional step cap for the self-describing, chunkable
/// reserved \`Migrate\` instruction.
pub struct Migrate;
`,
		`/// Accounts and optional step cap for the reserved \`Migrate\` instruction,
/// which only validates Lootbox state accounts that are already current.
pub struct Migrate;
`,
	);
	assertMigrationDocsRewritten(
		`/**
 * The framework-owned \`Migrate\` instruction: it runs the program's on-demand
 * account migrations on their own, so the payer authorizes exactly the
 * migration cost and the business instruction that follows sees current
 * data. The intended flow around any instruction that failed with a
 * migration version mismatch is catch -> migrate -> retry.
 */
export const MIGRATE_DISCRIMINATOR = 255;
`,
		`/**
 * The framework-owned \`Migrate\` instruction. Lootbox only validates state
 * accounts that are already current: it never migrates data or moves
 * lamports, and it rejects stale accounts, so retrying after it cannot fix a
 * migration version mismatch.
 */
export const MIGRATE_DISCRIMINATOR = 255;
`,
	);
});

test("rewrites account staleness guidance in every client", () => {
	// Trailing whitespace is only stripped after normalization runs.
	assertMigrationDocsRewritten(
		`\t/// The envelope names this account but the stored version predates this client: migrate the account on-chain, then retry.${" "}
\tStale { stored: u8 },
\t/// Decodes bytes and tells stale envelopes (migrate the account) apart.
`,
		`\t/// The envelope names this account but the stored version predates this client. Lootbox's \`Migrate\` instruction rejects it and cannot upgrade it.
\tStale { stored: u8 },
\t/// Decodes bytes and tells stale envelopes (\`Migrate\` cannot upgrade them) apart.
`,
	);
	assertMigrationDocsRewritten(
		`/**
 * this client's schema. Those are exactly the accounts
 * {@link getMigrateInstruction} can bring current; every other mismatch is
 * reported by the decoder when the account is decoded.
 *
 * \`\`\`ts
 * const account = await fetchEncodedAccount(rpc, address);
 * if (account.exists && vaultStateNeedsMigration(account.data)) {
 * 	// Migrate first, then retry the instruction that failed.
 * 	await send(getMigrateInstruction({ accounts: [address], payer }));
 * }
 * \`\`\`
 */
`,
		`/**
 * this client's schema. Lootbox cannot upgrade such an account:
 * {@link getMigrateInstruction} only validates current accounts and rejects
 * stale ones. Every other mismatch is reported by the decoder when the
 * account is decoded.
 */
`,
	);
	assertMigrationDocsRewritten(
		`/// than this client's schema — exactly the accounts [getMigrateInstruction]
/// can bring current. Decoding reports every other mismatch.
`,
		`/// than this client's schema. Lootbox cannot upgrade such an account:
/// [getMigrateInstruction] only validates current accounts and rejects stale
/// ones. Decoding reports every other mismatch.
`,
	);
});

test("fails generation on unrecognized migration guidance", () => {
	for (
		const source of [
			"/// Advance stale accounts in bounded chunks.\n",
			" * Migrate first, then send the instruction again.\n",
			"/** The payer funds rent deficits. */\n",
		]
	) {
		assert.throws(
			() => normalizeMigrationDocs(source),
			/Unrecognized migration documentation/,
		);
	}

	const code = 'const chunk = "migrate the account";\n';
	assert.equal(normalizeMigrationDocs(code), code);
});

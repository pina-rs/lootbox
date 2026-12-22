import { readdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

/** Codama's Dart renderer emits Object.hash with >20 arguments for large
 * accounts. Dart caps that API at 20; hashAll preserves the full field list.
 * Kept in the reproducible generation pipeline, never patched by hand.
 */
export function normalizeDartHashes(source) {
	return source.replace(/Object\.hash\(([\w\s,]+)\)/g, (match, fields) => {
		const argumentsList = fields.split(",").map((field) => field.trim()).filter(
			Boolean,
		);
		return argumentsList.length > 20 ? `Object.hashAll([${fields}])` : match;
	});
}

/** Some generated version-envelope tests use `N as u8` literal casts, which clippy's
 * `unnecessary_cast` rejects; rewrite them as `N_u8` literals.
 *
 * Older Pina releases also treated version zero as both stale and current.
 * Keep removing those impossible assertions so regeneration remains stable
 * across supported Pina upgrades.
 */
export function normalizeRustVersionEnvelopeTests(source) {
	const withoutCasts = source.replace(
		/envelope\((\d+) as u8\)/g,
		"envelope($1_u8)",
	);

	if (!isInitialVersionContract(withoutCasts)) return withoutCasts;
	return withoutCasts.replace(
		/^\t\tlet error = \w+::try_from_bytes\(&envelope\(0_u8\)\)\.err\(\)\.expect\("a stale envelope must fail"\);\n\t\tassert_eq!\(error, \w+::Stale \{ stored: 0 \}\);\n\t\tassert_eq!\(\w+::Stale \{ stored: 0 \}\.to_string\(\), "[^"]*"\);\n/gm,
		"",
	);
}

/** Older Pina releases emitted a `*_needs_migration` helper whose stale comparison
 * (`version < 0`) rustc rejects as a useless comparison for v0 contracts under
 * `-D warnings`. No envelope can predate the initial version, so the helper
 * is always false there.
 */
export function normalizeRustVersionEnvelopeGuards(source) {
	if (!isInitialVersionContract(source)) return source;
	return source.replace(
		/pub fn (\w+_needs_migration)\(data: &\[u8\]\) -> bool \{[\s\S]*?\n\}/,
		"pub fn $1(_data: &[u8]) -> bool {\n\tfalse\n}",
	);
}

/** Generated event projection tests assert a failure with `.err().expect(..)`.
 * Event projections implement `Debug`, so clippy's `err_expect` rejects that
 * form under `-D warnings`; `expect_err` states the same assertion.
 */
export function normalizeRustEventProjectionTests(source) {
	return source.replace(
		/(\s*)\.err\(\)\s*\.expect\("a future version must fail"\)/g,
		'$1.expect_err("a future version must fail")',
	);
}

function isInitialVersionContract(source) {
	return /pub const \w+_MIGRATION_VERSION: u\d+ = 0u\d;/.test(source);
}

/** Some generated reserved-Migrate modules leave a trailing comma in
 * TypeScript type argument lists, which tsc rejects (TS1009). Drop commas
 * that directly precede a closing angle bracket line. Kept in the
 * reproducible generation pipeline, never patched by hand.
 */
export function normalizeTypeScriptTypeArguments(source) {
	return source.replace(/,(\n\t*)>/g, "$1>");
}

/** Generated event log decoders read the envelope version with `bytes[1]`
 * after a length check that `noUncheckedIndexedAccess` cannot see. Narrow the
 * read with an explicit guard instead of widening the SDK's strict settings.
 */
export function normalizeTypeScriptEventVersionReads(source) {
	return source.replace(
		/^(\t+)const sourceVersion = (bytes\[\d+\]);\n(?!\1if \(sourceVersion === undefined\))/gm,
		'$1const sourceVersion = $2;\n$1if (sourceVersion === undefined) {\n$1\tthrow new RangeError("the event envelope has no version byte");\n$1}\n',
	);
}

/** Pina documents its reserved `Migrate` instruction as a chunked migration
 * executor. Lootbox only wires up validation (`process_migrate`): stale
 * accounts are rejected, `max_steps` applies nothing and no rent moves. Each
 * entry pairs a renderer comment block with its Lootbox wording; `{name}`
 * stands for a generated identifier.
 */
const MIGRATION_DOC_REWRITES = [
	// Rust `Migrate` struct and builder.
	[
		[
			"/// Accounts and optional step cap for the self-describing, chunkable",
			"/// reserved `Migrate` instruction.",
		],
		[
			"/// Accounts and optional step cap for the reserved `Migrate` instruction,",
			"/// which only validates Lootbox state accounts that are already current.",
		],
	],
	[
		[
			"/// Composes the self-describing, chunkable reserved `Migrate` instruction.",
			"///",
			"/// Pass any mix and count of stale program accounts in `self.accounts`",
			"/// (in any order). An omitted `payer` becomes the program-address",
			"/// placeholder (valid when no account grows). `system_program` defaults",
			"/// to the system program. Set `max_steps` to cap how many adjacent",
			"/// versions each account advances in this transaction.",
		],
		[
			"/// Composes the reserved `Migrate` instruction, which only validates.",
			"///",
			"/// Accounts are `[payer, system_program, ...accounts]`. Slot 0 is always",
			"/// the payer and slot 1 the system program; only the `self.accounts` tail",
			"/// may be in any order. Each tail entry must be a writable, program-owned",
			"/// Lootbox state account at the current schema version, listed once. Stale",
			"/// and unknown accounts are rejected.",
			"///",
			"/// No data changes and no rent moves, so leave `payer` as `None` to send",
			"/// the program-address placeholder. A supplied payer must sign.",
			"/// `system_program` defaults to the system program, the only address",
			"/// accepted in slot 1. `max_steps` is accepted but applies no steps.",
		],
	],
	// TypeScript `Migrate` module and builder.
	[
		[
			"* The framework-owned `Migrate` instruction: it runs the program's on-demand",
			"* account migrations on their own, so the payer authorizes exactly the",
			"* migration cost and the business instruction that follows sees current",
			"* data. The intended flow around any instruction that failed with a",
			"* migration version mismatch is catch -> migrate -> retry.",
		],
		[
			"* The framework-owned `Migrate` instruction. Lootbox only validates state",
			"* accounts that are already current: it never migrates data or moves",
			"* lamports, and it rejects stale accounts, so retrying after it cannot fix a",
			"* migration version mismatch.",
		],
	],
	[
		[
			"* Composes the self-describing, chunkable reserved `Migrate` instruction.",
			"*",
			"* Pass any combination or count of migratable account addresses in `accounts`",
			"* in any order; the program dispatches each account by discriminator under one",
			"* shared lamport budget. Pass `maxSteps` (`1..=255`) to advance accounts in",
			"* bounded chunks across multiple transactions. The `payer` funds rent deficits",
			"* and must be a writable signer; omit it when no migration needs funding.",
			"* `systemProgram` defaults to the system program, the only account the program",
			"* accepts in slot 1.",
		],
		[
			"* Composes the reserved `Migrate` instruction, which only validates.",
			"*",
			"* Accounts are `[payer, systemProgram, ...accounts]`. Slot 0 is always the",
			"* payer and slot 1 the system program; only the `accounts` tail may be in any",
			"* order. Each tail entry must be a writable, program-owned Lootbox state",
			"* account at the current schema version, listed once. Stale and unknown",
			"* accounts are rejected.",
			"*",
			"* No data changes and no rent moves, so omit `payer` to send the",
			"* program-address placeholder. A supplied payer must be a writable signer.",
			"* `systemProgram` defaults to the system program, the only address accepted",
			"* in slot 1. `maxSteps` (`1..=255`) is accepted but applies no steps.",
		],
	],
	// Dart `Migrate` builder.
	[
		[
			"/// Creates the self-describing, chunkable framework `Migrate` instruction: it",
			"/// runs the program's on-demand account migrations on their own, so the payer",
			"/// authorizes exactly the migration cost and the business instruction that",
			"/// follows sees current data. The intended flow around any instruction that",
			"/// failed with a migration version mismatch is catch -> migrate -> retry.",
			"///",
			"/// Pass any combination or count of migratable account addresses in [accounts]",
			"/// in any order; the program dispatches each account by discriminator under one",
			"/// shared lamport budget. Pass [maxSteps] (`1..=255`) to advance accounts in",
			"/// bounded chunks across multiple transactions. The [payer] funds rent deficits",
			"/// and must sign; omit it when no migration needs funding. [systemProgram]",
			"/// defaults to the system program, the only account the program accepts in slot",
			"/// 1.",
		],
		[
			"/// Creates the framework `Migrate` instruction, which only validates. Lootbox",
			"/// never migrates data or moves lamports here, and it rejects stale accounts,",
			"/// so retrying after it cannot fix a migration version mismatch.",
			"///",
			"/// Accounts are `[payer, systemProgram, ...accounts]`. Slot 0 is always the",
			"/// payer and slot 1 the system program; only the [accounts] tail may be in any",
			"/// order. Each tail entry must be a writable, program-owned Lootbox state",
			"/// account at the current schema version, listed once. Stale and unknown",
			"/// accounts are rejected.",
			"///",
			"/// No rent moves, so omit [payer] to send the program-address placeholder. A",
			"/// supplied payer must be a writable signer. [systemProgram] defaults to the",
			"/// system program, the only address accepted in slot 1. [maxSteps]",
			"/// (`1..=255`) is accepted but applies no steps.",
		],
	],
	// Account staleness helpers.
	[
		[
			"/// The envelope names this account but the stored version predates this client: migrate the account on-chain, then retry.",
		],
		[
			"/// The envelope names this account but the stored version predates this client. Lootbox's `Migrate` instruction rejects it and cannot upgrade it.",
		],
	],
	[
		[
			"* this client's schema. Those are exactly the accounts",
			"* {@link getMigrateInstruction} can bring current; every other mismatch is",
			"* reported by the decoder when the account is decoded.",
			"*",
			"* ```ts",
			"* const account = await fetchEncodedAccount(rpc, address);",
			"* if (account.exists && {name}(account.data)) {",
			"* \t// Migrate first, then retry the instruction that failed.",
			"* \tawait send(getMigrateInstruction({ accounts: [address], payer }));",
			"* }",
			"* ```",
		],
		[
			"* this client's schema. Lootbox cannot upgrade such an account:",
			"* {@link getMigrateInstruction} only validates current accounts and rejects",
			"* stale ones. Every other mismatch is reported by the decoder when the",
			"* account is decoded.",
		],
	],
	[
		[
			"/// than this client's schema — exactly the accounts [getMigrateInstruction]",
			"/// can bring current. Decoding reports every other mismatch.",
		],
		[
			"/// than this client's schema. Lootbox cannot upgrade such an account:",
			"/// [getMigrateInstruction] only validates current accounts and rejects stale",
			"/// ones. Decoding reports every other mismatch.",
		],
	],
];

/** Comment lines that still promise a migration Lootbox cannot perform. */
const STALE_MIGRATION_DOC =
	/^[ \t]*(?:\/\/|\/?\*).*(?:chunk|rent deficit|migration cost|migrate -> retry|migrate first|migrate the account|bring current).*$/im;

function commentBlockPattern(lines) {
	const body = lines.map((line) =>
		line.replace(/[.*+?^${}()|[\]\\]/g, "\\$&").replace(
			"\\{name\\}",
			"\\w+",
		)
	).join("[ \\t]*\\n\\1");

	return new RegExp(`^([ \\t]*)${body}[ \\t]*$`, "gm");
}

/** Rewrite generated migration guidance to match what Lootbox does. Only
 * comments change. Unrecognized wording fails generation, so a renderer
 * upgrade cannot silently restore the misleading text.
 */
export function normalizeMigrationDocs(source) {
	let normalized = source;

	for (const [stale, accurate] of MIGRATION_DOC_REWRITES) {
		normalized = normalized.replace(
			commentBlockPattern(stale),
			(_match, indent) => accurate.map((line) => indent + line).join("\n"),
		);
	}

	normalized = normalized.replace(
		/^([ \t]*\/\/\/.*tells stale envelopes )\(migrate the account\)/gm,
		"$1(`Migrate` cannot upgrade them)",
	);
	const unrecognized = normalized.match(STALE_MIGRATION_DOC)?.[0];

	if (unrecognized) {
		throw new Error(
			`Unrecognized migration documentation: ${unrecognized.trim()}`,
		);
	}

	return normalized;
}

function normalizeMigrationDocsDirectory(directory) {
	for (const entry of readdirSync(directory, { withFileTypes: true })) {
		const path = join(directory, entry.name);

		if (entry.isDirectory()) {
			normalizeMigrationDocsDirectory(path);
			continue;
		}

		if (!/\.(?:dart|rs|ts)$/.test(entry.name)) continue;
		const source = readFileSync(path, "utf8");
		const normalized = normalizeMigrationDocs(source);

		if (normalized !== source) writeFileSync(path, normalized);
	}
}

function normalizeDirectory(directory) {
	for (const entry of readdirSync(directory, { withFileTypes: true })) {
		const path = join(directory, entry.name);

		if (entry.isDirectory()) {
			normalizeDirectory(path);
			continue;
		}

		if (!entry.name.endsWith(".dart")) continue;
		const source = readFileSync(path, "utf8");
		const normalized = normalizeDartHashes(source);

		if (normalized !== source) writeFileSync(path, normalized);
	}
}

function normalizeTypeScriptDirectory(directory) {
	for (const entry of readdirSync(directory, { withFileTypes: true })) {
		const path = join(directory, entry.name);

		if (entry.isDirectory()) {
			normalizeTypeScriptDirectory(path);
			continue;
		}

		if (!entry.name.endsWith(".ts")) continue;
		const source = readFileSync(path, "utf8");
		const normalized = normalizeTypeScriptEventVersionReads(
			normalizeTypeScriptTypeArguments(source),
		);

		if (normalized !== source) writeFileSync(path, normalized);
	}
}

function normalizeRustAccounts(directory) {
	for (const entry of readdirSync(directory, { withFileTypes: true })) {
		const path = join(directory, entry.name);

		if (entry.isDirectory()) {
			normalizeRustAccounts(path);
			continue;
		}

		if (!entry.name.endsWith(".rs")) continue;
		const source = readFileSync(path, "utf8");
		const normalized = normalizeRustVersionEnvelopeGuards(
			normalizeRustVersionEnvelopeTests(source),
		);

		if (normalized !== source) writeFileSync(path, normalized);
	}
}

function normalizeRustEvents(directory) {
	for (const entry of readdirSync(directory, { withFileTypes: true })) {
		const path = join(directory, entry.name);

		if (!entry.isFile() || !entry.name.endsWith(".rs")) continue;
		const source = readFileSync(path, "utf8");
		const normalized = normalizeRustEventProjectionTests(source);

		if (normalized !== source) writeFileSync(path, normalized);
	}
}

export function normalizeRustManifest(source) {
	let manifest = source
		.replace(/^name = "[^"]+"$/m, 'name = "lootbox_program_client"')
		.replace(/version = "[^"]+"/, "version.workspace = true")
		.replace(/edition = "[^"]+"/, "edition.workspace = true");

	if (!/^name = "lootbox_program_client"$/m.test(manifest)) {
		manifest = manifest.replace(
			"[package]\n",
			'[package]\nname = "lootbox_program_client"\n',
		);
	}

	if (!/^publish = false$/m.test(manifest)) {
		manifest = manifest.replace("[package]\n", "[package]\npublish = false\n");
	}

	if (!manifest.includes('description = "Generated interface')) {
		manifest = manifest.replace(
			"[dependencies]",
			'description = "Generated interface and CPI helpers for the Pina Lootbox program"\nlicense.workspace = true\nhomepage.workspace = true\nrepository.workspace = true\n\n[dependencies]',
		);
	}

	return manifest;
}

export function normalizeDartManifest(source, version) {
	const repository =
		"https://github.com/pina-rs/lootbox/tree/main/clients/dart";
	let manifest = source
		.replace(/^name: .*$/m, "name: lootbox_program_client")
		.replace(/^version: .*$/m, `version: ${version}`)
		.replace(
			/^description: .*$/m,
			"description: Generated Codama client for the Pina lootbox program.",
		);

	if (!/^publish_to: none$/m.test(manifest)) {
		manifest = `publish_to: none\n${manifest}`;
	}

	if (/^repository:/m.test(manifest)) {
		manifest = manifest.replace(
			/^repository:.*$/m,
			`repository: ${repository}`,
		);
	} else {
		manifest = manifest.replace(
			/^(version: .*\n)/m,
			`$1repository: ${repository}\n`,
		);
	}

	return manifest;
}

function manifestVersion(source, pattern, label) {
	const version = source.match(pattern)?.[1];

	if (!version) throw new Error(`Cannot read ${label} package version`);

	return version;
}

/** Fail generation before one published client can drift from the others. */
export function assertWorkspaceVersions(
	typescriptVersion,
	cargoManifest,
	dartManifest,
) {
	const cargoVersion = manifestVersion(
		cargoManifest,
		/\[workspace\.package\][\s\S]*?^version\s*=\s*"([^"]+)"/m,
		"Cargo workspace",
	);
	const dartVersion = manifestVersion(
		dartManifest,
		/^version:\s*([^\s#]+)/m,
		"Dart SDK",
	);

	if (cargoVersion !== typescriptVersion || dartVersion !== typescriptVersion) {
		throw new Error(
			`Client versions must match: Cargo ${cargoVersion}, Dart ${dartVersion}, TypeScript ${typescriptVersion}`,
		);
	}
}

function normalizeRustClient(root) {
	const manifestPath = join(root, "Cargo.toml");
	const libraryPath = join(root, "src/lib.rs");
	writeFileSync(
		manifestPath,
		normalizeRustManifest(readFileSync(manifestPath, "utf8")),
	);

	const library = readFileSync(libraryPath, "utf8");
	let normalizedLibrary = library;

	for (const module of ["cpi", "proof"]) {
		if (!normalizedLibrary.includes(`pub mod ${module};`)) {
			normalizedLibrary = `pub mod ${module};\n${normalizedLibrary}`;
		}
	}

	if (!normalizedLibrary.includes("pub use proof::*;")) {
		normalizedLibrary = `${normalizedLibrary.trimEnd()}\npub use proof::*;\n`;
	}

	if (normalizedLibrary !== library) {
		writeFileSync(libraryPath, normalizedLibrary);
	}
}

function ensureExport(path, statement) {
	const source = readFileSync(path, "utf8");

	if (!source.includes(statement)) {
		writeFileSync(path, `${source.trimEnd()}\n${statement}\n`);
	}
}

if (
	process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)
) {
	const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
	const version = JSON.parse(readFileSync(
		resolve(root, "sdks/typescript/package.json"),
		"utf8",
	)).version;
	const dartSdkManifestPath = resolve(root, "sdks/dart/pubspec.yaml");
	assertWorkspaceVersions(
		version,
		readFileSync(resolve(root, "Cargo.toml"), "utf8"),
		readFileSync(dartSdkManifestPath, "utf8"),
	);
	normalizeDirectory(
		resolve(root, "clients/dart/lib"),
	);
	ensureExport(
		resolve(root, "clients/dart/lib/lootbox_program.dart"),
		"export 'src/proof_accounts.dart';",
	);
	const dartManifestPath = resolve(
		root,
		"clients/dart/pubspec.yaml",
	);

	writeFileSync(
		dartManifestPath,
		normalizeDartManifest(readFileSync(dartManifestPath, "utf8"), version),
	);
	normalizeRustClient(
		resolve(root, "clients/rust/lootbox_program"),
	);
	normalizeRustAccounts(
		resolve(
			root,
			"clients/rust/lootbox_program/src/generated/accounts",
		),
	);
	normalizeRustEvents(
		resolve(
			root,
			"clients/rust/lootbox_program/src/generated/events",
		),
	);
	normalizeTypeScriptDirectory(
		resolve(
			root,
			"clients/typescript/lootbox_program/src/generated",
		),
	);
	ensureExport(
		resolve(root, "clients/typescript/lootbox_program/src/index.ts"),
		'export * from "./proofAccounts.js";',
	);
	for (
		const generated of [
			"clients/dart/lib/src/generated",
			"clients/rust/lootbox_program/src/generated",
			"clients/typescript/lootbox_program/src/generated",
		]
	) {
		normalizeMigrationDocsDirectory(resolve(root, generated));
	}
	// Keep the generated client on the ergonomic SDK's Kit range, which follows
	// the token instruction builders. Codama's default package versions lag it.
	const manifestPath = resolve(
		root,
		"clients/typescript/lootbox_program/package.json",
	);
	const manifest = JSON.parse(readFileSync(manifestPath, "utf8"));
	manifest.name = "@pina-rs/lootbox-program-client";
	manifest.version = version;
	manifest.private = true;
	manifest.description =
		"Generated TypeScript interface for the Pina Lootbox program";
	manifest.license = "Apache-2.0";
	manifest.repository =
		"https://github.com/pina-rs/lootbox/tree/main/clients/typescript/lootbox_program";
	manifest.publishConfig = { access: "public" };
	manifest.files = ["src"];
	const kitRange = sdkKitRange(root);
	manifest.dependencies["@solana/program-client-core"] = kitRange;
	manifest.peerDependencies["@solana/kit"] = kitRange;
	const sortedManifest = Object.fromEntries(
		Object.entries(manifest).sort(([left], [right]) =>
			left.localeCompare(right)
		),
	);
	writeFileSync(manifestPath, `${JSON.stringify(sortedManifest, null, 2)}\n`);
}

/** The ergonomic SDK owns the workspace's `@solana/kit` range; the generated
 * client and its `@solana/program-client-core` companion follow it.
 */
export function sdkKitRange(root) {
	const sdk = JSON.parse(
		readFileSync(resolve(root, "sdks/typescript/package.json"), "utf8"),
	);
	const range = sdk.dependencies?.["@solana/kit"];

	if (typeof range !== "string" || range.length === 0) {
		throw new Error("sdks/typescript/package.json must depend on @solana/kit");
	}

	return range;
}

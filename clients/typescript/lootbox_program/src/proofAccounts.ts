import {
	AccountRole,
	type AccountMeta,
	type Address,
	type Instruction,
	type InstructionWithAccounts,
} from "@solana/kit";

type InstructionWithAccountList<TProgram extends string> = Instruction<TProgram> &
	InstructionWithAccounts<readonly AccountMeta[]>;

/** Largest proof tail accepted by the on-chain Bubblegum adapter. */
export const MAX_BUBBLEGUM_PROOF_ACCOUNTS = 16;

/**
 * Append the Bubblegum proof as readonly remaining accounts. Generated
 * instructions carry only their fixed accounts. Empty proofs are valid for
 * full-canopy trees.
 */
export function withBubblegumProofAccounts<TProgram extends string>(
	instruction: InstructionWithAccountList<TProgram>,
	proofAccounts: readonly Address[],
): InstructionWithAccountList<TProgram> {
	if (proofAccounts.length > MAX_BUBBLEGUM_PROOF_ACCOUNTS) {
		throw new RangeError(
			`Bubblegum proofs may contain at most ${MAX_BUBBLEGUM_PROOF_ACCOUNTS} accounts`,
		);
	}
	return Object.freeze({
		...instruction,
		accounts: Object.freeze([
			...instruction.accounts,
			...proofAccounts.map((address) =>
				Object.freeze({ address, role: AccountRole.READONLY })
			),
		]),
	});
}

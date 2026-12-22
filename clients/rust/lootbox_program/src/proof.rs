//! Off-chain helpers for variable-length Bubblegum proof accounts.

use solana_instruction::AccountMeta;
use solana_instruction::Instruction;
use solana_program_error::ProgramError;
use solana_pubkey::Pubkey;

/// Largest proof tail accepted by the on-chain Bubblegum adapter.
pub const MAX_BUBBLEGUM_PROOF_ACCOUNTS: usize = 16;

/// Appends the Bubblegum proof as readonly remaining accounts. Generated
/// instructions carry only their fixed accounts. Empty proofs are valid for
/// full-canopy trees.
pub fn with_bubblegum_proof_accounts(
	mut instruction: Instruction,
	proof_accounts: &[Pubkey],
) -> Result<Instruction, ProgramError> {
	if proof_accounts.len() > MAX_BUBBLEGUM_PROOF_ACCOUNTS {
		return Err(ProgramError::InvalidArgument);
	}
	instruction.accounts.extend(
		proof_accounts
			.iter()
			.map(|address| AccountMeta::new_readonly(*address, false)),
	);
	Ok(instruction)
}

#[cfg(test)]
mod tests {
	use super::*;

	#[test]
	fn appends_zero_or_many_proof_nodes() {
		let program_id = Pubkey::new_unique();
		let fixed = AccountMeta::new(Pubkey::new_unique(), true);
		let base = Instruction::new_with_bytes(program_id, &[1], vec![fixed.clone()]);
		let empty = with_bubblegum_proof_accounts(base.clone(), &[]).expect("empty proof");
		assert_eq!(empty.accounts, vec![fixed.clone()]);

		let proof = [Pubkey::new_unique(), Pubkey::new_unique()];
		let expanded = with_bubblegum_proof_accounts(base, &proof).expect("proof");
		assert_eq!(
			expanded.accounts,
			vec![
				fixed,
				AccountMeta::new_readonly(proof[0], false),
				AccountMeta::new_readonly(proof[1], false),
			],
		);
	}

	#[test]
	fn rejects_oversized_proofs() {
		let base = Instruction::new_with_bytes(Pubkey::new_unique(), &[1], vec![]);
		let oversized = [Pubkey::new_unique(); MAX_BUBBLEGUM_PROOF_ACCOUNTS + 1];
		assert_eq!(
			with_bubblegum_proof_accounts(base, &oversized),
			Err(ProgramError::InvalidArgument),
		);
	}
}

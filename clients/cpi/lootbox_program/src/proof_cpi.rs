//! Variable-length Bubblegum proof CPI helpers for prize pool items.
//!
//! Pina's generated CPI surface carries only an instruction's fixed accounts.
//! These wrappers preserve the generated instruction data while appending the
//! protocol's variable proof-node slice. The compressed NFT and stranded pool
//! item instructions are covered by [`crate::remaining_cpi`].

use alloc::vec::Vec;

use pina::AccountView;
use pina::InstructionAccount;
use pina::InstructionView;
use pina::ProgramError;
use pina::ProgramResult;
use pina::Signer;

use crate::ClaimPrizePoolItemIx;
use crate::DepositPrizePoolItemIx;
use crate::ProgramAccount;
use crate::ReclaimPrizePoolItemIx;

/// Largest Bubblegum proof accepted by the typed CPI helpers.
pub const MAX_BUBBLEGUM_PROOF_ACCOUNTS: usize = 16;
const MAX_CPI_ACCOUNTS: usize = 64;

#[derive(Clone, Copy)]
pub(crate) struct AccountSpec<'a> {
	view: &'a AccountView,
	writable: bool,
	signer: bool,
}

impl<'a> AccountSpec<'a> {
	pub(crate) const fn readonly(view: &'a AccountView) -> Self {
		Self {
			view,
			writable: false,
			signer: false,
		}
	}

	pub(crate) const fn readonly_signer(view: &'a AccountView) -> Self {
		Self {
			view,
			writable: false,
			signer: true,
		}
	}

	pub(crate) fn writable(view: &'a AccountView) -> Result<Self, ProgramError> {
		if !view.is_writable() {
			return Err(ProgramError::InvalidAccountData);
		}
		Ok(Self {
			view,
			writable: true,
			signer: false,
		})
	}

	pub(crate) fn writable_signer(view: &'a AccountView) -> Result<Self, ProgramError> {
		let mut result = Self::writable(view)?;
		result.signer = true;
		Ok(result)
	}
}

fn assert_proof_bound(length: usize) -> ProgramResult {
	if length > MAX_BUBBLEGUM_PROOF_ACCOUNTS {
		return Err(ProgramError::InvalidArgument);
	}
	Ok(())
}

/// Order the CPI accounts: the fixed accounts, then the readonly tail.
pub(crate) fn compose_accounts<'a>(
	fixed: &[AccountSpec<'a>],
	proof_accounts: &'a [AccountView],
) -> Result<(Vec<InstructionAccount<'a>>, Vec<&'a AccountView>), ProgramError> {
	let count = fixed
		.len()
		.checked_add(proof_accounts.len())
		.ok_or(ProgramError::InvalidArgument)?;
	if count > MAX_CPI_ACCOUNTS {
		return Err(ProgramError::InvalidArgument);
	}
	let mut instruction_accounts = Vec::with_capacity(count);
	let mut account_views = Vec::with_capacity(count);
	for account in fixed {
		instruction_accounts.push(InstructionAccount::new(
			account.view.address(),
			account.writable,
			account.signer,
		));
		account_views.push(account.view);
	}
	for account in proof_accounts {
		instruction_accounts.push(InstructionAccount::readonly(account.address()));
		account_views.push(account);
	}
	Ok((instruction_accounts, account_views))
}

pub(crate) fn invoke_with_proof(
	program: &ProgramAccount<'_>,
	fixed: &[AccountSpec<'_>],
	proof_accounts: &[AccountView],
	data: &[u8],
	signers: &[Signer<'_, '_>],
) -> ProgramResult {
	assert_proof_bound(proof_accounts.len())?;
	let (instruction_accounts, account_views) = compose_accounts(fixed, proof_accounts)?;
	let instruction = InstructionView {
		program_id: program.address(),
		accounts: &instruction_accounts,
		data,
	};
	pina::pinocchio::cpi::invoke_signed_with_bounds::<MAX_CPI_ACCOUNTS, _>(
		&instruction,
		&account_views,
		signers,
	)
}

/// Deposit one compressed asset with its leaf-to-root proof nodes.
#[derive(Clone, Copy)]
#[must_use = "the CPI has no effect until invoke or invoke_signed is called"]
pub struct DepositPrizePoolItemWithProof<'account> {
	pub authority: &'account AccountView,
	pub template: &'account AccountView,
	pub bundle: &'account AccountView,
	pub prize_pool: &'account AccountView,
	pub prize_pool_item: &'account AccountView,
	pub tree_config: &'account AccountView,
	pub merkle_tree: &'account AccountView,
	pub bubblegum_program: &'account AccountView,
	pub log_wrapper: &'account AccountView,
	pub compression_program: &'account AccountView,
	pub system_program: &'account AccountView,
	pub proof_accounts: &'account [AccountView],
	pub ix: DepositPrizePoolItemIx,
}

impl<'account> DepositPrizePoolItemWithProof<'account> {
	pub(crate) fn fixed_accounts(&self) -> Result<[AccountSpec<'account>; 11], ProgramError> {
		Ok([
			AccountSpec::writable_signer(self.authority)?,
			AccountSpec::readonly(self.template),
			AccountSpec::readonly(self.bundle),
			AccountSpec::writable(self.prize_pool)?,
			AccountSpec::writable(self.prize_pool_item)?,
			AccountSpec::readonly(self.tree_config),
			AccountSpec::writable(self.merkle_tree)?,
			AccountSpec::readonly(self.bubblegum_program),
			AccountSpec::readonly(self.log_wrapper),
			AccountSpec::readonly(self.compression_program),
			AccountSpec::readonly(self.system_program),
		])
	}

	pub fn invoke(&self, program: &ProgramAccount<'_>) -> ProgramResult {
		self.invoke_signed(program, &[])
	}

	pub fn invoke_signed(
		&self,
		program: &ProgramAccount<'_>,
		signers: &[Signer<'_, '_>],
	) -> ProgramResult {
		invoke_with_proof(
			program,
			&self.fixed_accounts()?,
			self.proof_accounts,
			&self.ix.to_bytes()?,
			signers,
		)
	}
}

/// Deliver the entropy-selected asset with its current leaf-to-root proof.
#[derive(Clone, Copy)]
#[must_use = "the CPI has no effect until invoke or invoke_signed is called"]
pub struct ClaimPrizePoolItemWithProof<'account> {
	pub template: &'account AccountView,
	pub opening: &'account AccountView,
	pub bundle: &'account AccountView,
	pub prize_pool: &'account AccountView,
	pub prize_pool_item: &'account AccountView,
	pub recipient: &'account AccountView,
	pub rent_refund: &'account AccountView,
	pub tree_config: &'account AccountView,
	pub merkle_tree: &'account AccountView,
	pub bubblegum_program: &'account AccountView,
	pub log_wrapper: &'account AccountView,
	pub compression_program: &'account AccountView,
	pub system_program: &'account AccountView,
	pub proof_accounts: &'account [AccountView],
	pub ix: ClaimPrizePoolItemIx<'account>,
}

impl<'account> ClaimPrizePoolItemWithProof<'account> {
	pub(crate) fn fixed_accounts(&self) -> Result<[AccountSpec<'account>; 13], ProgramError> {
		Ok([
			AccountSpec::readonly(self.template),
			AccountSpec::writable(self.opening)?,
			AccountSpec::writable(self.bundle)?,
			AccountSpec::writable(self.prize_pool)?,
			AccountSpec::writable(self.prize_pool_item)?,
			AccountSpec::readonly(self.recipient),
			AccountSpec::writable(self.rent_refund)?,
			AccountSpec::readonly(self.tree_config),
			AccountSpec::writable(self.merkle_tree)?,
			AccountSpec::readonly(self.bubblegum_program),
			AccountSpec::readonly(self.log_wrapper),
			AccountSpec::readonly(self.compression_program),
			AccountSpec::readonly(self.system_program),
		])
	}

	pub fn invoke(&self, program: &ProgramAccount<'_>) -> ProgramResult {
		self.invoke_signed(program, &[])
	}

	pub fn invoke_signed(
		&self,
		program: &ProgramAccount<'_>,
		signers: &[Signer<'_, '_>],
	) -> ProgramResult {
		invoke_with_proof(
			program,
			&self.fixed_accounts()?,
			self.proof_accounts,
			&self.ix.to_bytes()?,
			signers,
		)
	}
}

/// Recover one pool asset with its current leaf-to-root proof.
#[derive(Clone, Copy)]
#[must_use = "the CPI has no effect until invoke or invoke_signed is called"]
pub struct ReclaimPrizePoolItemWithProof<'account> {
	pub authority: &'account AccountView,
	pub template: &'account AccountView,
	pub box_mint: &'account AccountView,
	pub bundle: &'account AccountView,
	pub prize_pool: &'account AccountView,
	pub prize_pool_item: &'account AccountView,
	pub tree_config: &'account AccountView,
	pub merkle_tree: &'account AccountView,
	pub bubblegum_program: &'account AccountView,
	pub log_wrapper: &'account AccountView,
	pub compression_program: &'account AccountView,
	pub system_program: &'account AccountView,
	pub proof_accounts: &'account [AccountView],
	pub ix: ReclaimPrizePoolItemIx<'account>,
}

impl<'account> ReclaimPrizePoolItemWithProof<'account> {
	pub(crate) fn fixed_accounts(&self) -> Result<[AccountSpec<'account>; 12], ProgramError> {
		Ok([
			AccountSpec::writable_signer(self.authority)?,
			AccountSpec::readonly(self.template),
			AccountSpec::readonly(self.box_mint),
			AccountSpec::writable(self.bundle)?,
			AccountSpec::writable(self.prize_pool)?,
			AccountSpec::writable(self.prize_pool_item)?,
			AccountSpec::readonly(self.tree_config),
			AccountSpec::writable(self.merkle_tree)?,
			AccountSpec::readonly(self.bubblegum_program),
			AccountSpec::readonly(self.log_wrapper),
			AccountSpec::readonly(self.compression_program),
			AccountSpec::readonly(self.system_program),
		])
	}

	pub fn invoke(&self, program: &ProgramAccount<'_>) -> ProgramResult {
		self.invoke_signed(program, &[])
	}

	pub fn invoke_signed(
		&self,
		program: &ProgramAccount<'_>,
		signers: &[Signer<'_, '_>],
	) -> ProgramResult {
		invoke_with_proof(
			program,
			&self.fixed_accounts()?,
			self.proof_accounts,
			&self.ix.to_bytes()?,
			signers,
		)
	}
}

#[cfg(test)]
mod tests {
	use super::*;

	#[test]
	fn proof_bound_accepts_protocol_limit_and_rejects_larger_slices() {
		assert_eq!(assert_proof_bound(0), Ok(()));
		assert_eq!(assert_proof_bound(16), Ok(()));
		assert_eq!(assert_proof_bound(17), Err(ProgramError::InvalidArgument),);
	}
}

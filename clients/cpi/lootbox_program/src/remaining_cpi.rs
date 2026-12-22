//! Proof tails for the generated CPI instructions.
//!
//! Generated instructions carry only their fixed accounts. These methods reuse
//! the generated accounts and instruction data, then append zero through
//! [`MAX_BUBBLEGUM_PROOF_ACCOUNTS`](crate::MAX_BUBBLEGUM_PROOF_ACCOUNTS)
//! Bubblegum proof nodes in leaf-to-root order as readonly accounts.
//!
//! This covers the compressed NFT and stranded pool item instructions. The
//! other prize pool instructions are covered by [`crate::proof_cpi`].

use pina::AccountView;
use pina::ProgramError;
use pina::ProgramResult;
use pina::Signer;

use crate::ClaimCompressedNftPrize;
use crate::ClaimStrandedPrizePoolItem;
use crate::FundCompressedNftPrize;
use crate::ProgramAccount;
use crate::ReclaimCompressedNftPrize;
use crate::proof_cpi::AccountSpec;
use crate::proof_cpi::invoke_with_proof;

macro_rules! impl_invoke_with_proof {
	($($instruction:ty),+ $(,)?) => {$(
		impl $instruction {
			/// Invokes the instruction with its Bubblegum proof nodes.
			pub fn invoke_with_proof(
				&self,
				program: &ProgramAccount<'_>,
				proof_accounts: &[AccountView],
			) -> ProgramResult {
				self.invoke_signed_with_proof(program, proof_accounts, &[])
			}

			/// Invokes with Bubblegum proof nodes, signing with the PDA seeds.
			pub fn invoke_signed_with_proof(
				&self,
				program: &ProgramAccount<'_>,
				proof_accounts: &[AccountView],
				signers: &[Signer<'_, '_>],
			) -> ProgramResult {
				invoke_with_proof(
					program,
					&self.fixed_accounts()?,
					proof_accounts,
					&self.ix.to_bytes()?,
					signers,
				)
			}
		}
	)+};
}

impl_invoke_with_proof!(
	FundCompressedNftPrize<'_>,
	ClaimCompressedNftPrize<'_>,
	ReclaimCompressedNftPrize<'_>,
	ClaimStrandedPrizePoolItem<'_, '_>,
);

impl<'account> FundCompressedNftPrize<'account> {
	fn fixed_accounts(&self) -> Result<[AccountSpec<'account>; 9], ProgramError> {
		Ok([
			AccountSpec::readonly_signer(self.authority),
			AccountSpec::readonly(self.template),
			AccountSpec::writable(self.bundle)?,
			AccountSpec::readonly(self.tree_config),
			AccountSpec::writable(self.merkle_tree)?,
			AccountSpec::readonly(self.bubblegum_program),
			AccountSpec::readonly(self.log_wrapper),
			AccountSpec::readonly(self.compression_program),
			AccountSpec::readonly(self.system_program),
		])
	}
}

impl<'account> ClaimCompressedNftPrize<'account> {
	fn fixed_accounts(&self) -> Result<[AccountSpec<'account>; 10], ProgramError> {
		Ok([
			AccountSpec::readonly(self.template),
			AccountSpec::writable(self.opening)?,
			AccountSpec::writable(self.bundle)?,
			AccountSpec::readonly(self.recipient),
			AccountSpec::readonly(self.tree_config),
			AccountSpec::writable(self.merkle_tree)?,
			AccountSpec::readonly(self.bubblegum_program),
			AccountSpec::readonly(self.log_wrapper),
			AccountSpec::readonly(self.compression_program),
			AccountSpec::readonly(self.system_program),
		])
	}
}

impl<'account> ReclaimCompressedNftPrize<'account> {
	fn fixed_accounts(&self) -> Result<[AccountSpec<'account>; 10], ProgramError> {
		Ok([
			AccountSpec::readonly_signer(self.authority),
			AccountSpec::readonly(self.template),
			AccountSpec::readonly(self.box_mint),
			AccountSpec::writable(self.bundle)?,
			AccountSpec::readonly(self.tree_config),
			AccountSpec::writable(self.merkle_tree)?,
			AccountSpec::readonly(self.bubblegum_program),
			AccountSpec::readonly(self.log_wrapper),
			AccountSpec::readonly(self.compression_program),
			AccountSpec::readonly(self.system_program),
		])
	}
}

impl<'account> ClaimStrandedPrizePoolItem<'account, '_> {
	fn fixed_accounts(&self) -> Result<[AccountSpec<'account>; 13], ProgramError> {
		Ok([
			AccountSpec::readonly(self.template),
			AccountSpec::writable(self.opening)?,
			AccountSpec::writable(self.bundle)?,
			AccountSpec::readonly(self.prize_pool),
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
}

/// The generated Rust client, rendered from the same IDL, is the oracle for
/// account order, privileges, and instruction data.
#[cfg(test)]
#[allow(unsafe_code)]
mod tests {
	use alloc::boxed::Box;
	use alloc::vec::Vec;

	use lootbox_program_client::instructions as client;
	use pina::pinocchio::account::NOT_BORROWED;
	use pina::pinocchio::account::RuntimeAccount;
	use solana_instruction::AccountMeta;
	use solana_pubkey::Pubkey;

	use super::*;
	use crate::proof_cpi::compose_accounts;
	use crate::*;

	const PROOF_LIMIT: usize = MAX_BUBBLEGUM_PROOF_ACCOUNTS;

	fn account(address: [u8; 32], writable: bool, executable: bool) -> AccountView {
		let raw = Box::leak(Box::new(RuntimeAccount {
			borrow_state: NOT_BORROWED,
			is_writable: u8::from(writable),
			executable: u8::from(executable),
			address: address.into(),
			..RuntimeAccount::default()
		}));
		// SAFETY: `raw` is leaked, so it outlives the view, and `data_len` is
		// zero, so no account data follows the header.
		unsafe { AccountView::new_unchecked(raw) }
	}

	/// Writable and unsigned, so every privilege comes from the helper. Leaked
	/// so the instruction built by `matches_client` can outlive its expansion.
	fn view(seed: u8) -> &'static AccountView {
		Box::leak(Box::new(account([seed; 32], true, false)))
	}

	fn tail(count: usize) -> Vec<AccountView> {
		(0..count)
			.map(|index| account([100 + index as u8; 32], true, false))
			.collect()
	}

	fn key(view: &AccountView) -> Pubkey {
		Pubkey::new_from_array(view.address().to_bytes())
	}

	fn program() -> AccountView {
		account(LOOTBOX_PROGRAM_ID.to_bytes(), false, true)
	}

	fn assert_composed(
		fixed: &[AccountSpec<'_>],
		data: &[u8],
		expected: &solana_instruction::Instruction,
	) {
		assert_eq!(data, expected.data);
		for count in [0, 2] {
			let remaining = tail(count);
			let (metas, views) = compose_accounts(fixed, &remaining).expect("compose");
			let actual: Vec<AccountMeta> = metas
				.iter()
				.map(|meta| {
					AccountMeta {
						pubkey: Pubkey::new_from_array(meta.address.to_bytes()),
						is_signer: meta.is_signer,
						is_writable: meta.is_writable,
					}
				})
				.collect();
			let mut accounts = expected.accounts.clone();
			accounts.extend(
				remaining
					.iter()
					.map(|view| AccountMeta::new_readonly(key(view), false)),
			);
			assert_eq!(actual, accounts);
			for (view, meta) in views.iter().zip(&metas) {
				assert_eq!(view.address(), meta.address);
			}
		}
	}

	/// Builds the CPI and client values from one account list and compares them.
	macro_rules! matches_client {
		(
			$cpi_type:ident => $name:ident, $data:ident, [$($field:ident),+], $ix:expr, $configure:expr
			$(, $proof_field:ident)?
		) => {{
			let mut seed = 0;
			$(
				seed += 1;
				let $field = view(seed);
			)+
			let cpi = $cpi_type {
				$($field,)+
				$($proof_field: &[],)?
				ix: $ix,
			};
			let expected = client::$name {
				$($field: key($field),)+
			}
			.instruction(client::$data::new($configure).expect("client data"));
			assert_eq!(expected.program_id.to_bytes(), LOOTBOX_PROGRAM_ID.to_bytes());
			assert_composed(
				&cpi.fixed_accounts().expect("fixed accounts"),
				&cpi.ix.to_bytes().expect("instruction data"),
				&expected,
			);
			cpi
		}};
	}

	macro_rules! assert_proof_bounds {
		($cpi:ident) => {{
			let program_view = program();
			let program = ProgramAccount::try_new(&program_view).expect("program");
			assert_eq!($cpi.invoke_with_proof(&program, &[]), Ok(()));
			assert_eq!($cpi.invoke_with_proof(&program, &tail(PROOF_LIMIT)), Ok(()));
			assert_eq!(
				$cpi.invoke_with_proof(&program, &tail(PROOF_LIMIT + 1)),
				Err(ProgramError::InvalidArgument)
			);
		}};
	}

	#[test]
	fn fund_compressed_nft() {
		let cpi = matches_client!(
			FundCompressedNftPrize => FundCompressedNftPrize,
			FundCompressedNftPrizeInstructionData,
			[
				authority,
				template,
				bundle,
				tree_config,
				merkle_tree,
				bubblegum_program,
				log_wrapper,
				compression_program,
				system_program
			],
			FundCompressedNftPrizeIx {
				root: [1; 32],
				data_hash: [2; 32],
				creator_hash: [3; 32],
				nonce: 4,
				index: 5,
			},
			|data| {
				data.root = [1; 32];
				data.data_hash = [2; 32];
				data.creator_hash = [3; 32];
				data.nonce = 4.into();
				data.index = 5.into();
			}
		);
		assert_proof_bounds!(cpi);
	}

	#[test]
	fn claim_compressed_nft() {
		let cpi = matches_client!(
			ClaimCompressedNftPrize => ClaimCompressedNftPrize,
			ClaimCompressedNftPrizeInstructionData,
			[
				template,
				opening,
				bundle,
				recipient,
				tree_config,
				merkle_tree,
				bubblegum_program,
				log_wrapper,
				compression_program,
				system_program
			],
			ClaimCompressedNftPrizeIx {
				asset_index: 6,
				root: [1; 32],
				data_hash: [2; 32],
				creator_hash: [3; 32],
				nonce: 4,
				index: 5,
			},
			|data| {
				data.asset_index = 6;
				data.root = [1; 32];
				data.data_hash = [2; 32];
				data.creator_hash = [3; 32];
				data.nonce = 4.into();
				data.index = 5.into();
			}
		);
		assert_proof_bounds!(cpi);
	}

	#[test]
	fn reclaim_compressed_nft() {
		let cpi = matches_client!(
			ReclaimCompressedNftPrize => ReclaimCompressedNftPrize,
			ReclaimCompressedNftPrizeInstructionData,
			[
				authority,
				template,
				box_mint,
				bundle,
				tree_config,
				merkle_tree,
				bubblegum_program,
				log_wrapper,
				compression_program,
				system_program
			],
			ReclaimCompressedNftPrizeIx {
				asset_index: 6,
				root: [1; 32],
				data_hash: [2; 32],
				creator_hash: [3; 32],
				nonce: 4,
				index: 5,
			},
			|data| {
				data.asset_index = 6;
				data.root = [1; 32];
				data.data_hash = [2; 32];
				data.creator_hash = [3; 32];
				data.nonce = 4.into();
				data.index = 5.into();
			}
		);
		assert_proof_bounds!(cpi);
	}

	#[test]
	fn claim_stranded_prize_pool_item() {
		let cpi = matches_client!(
			ClaimStrandedPrizePoolItem => ClaimStrandedPrizePoolItem,
			ClaimStrandedPrizePoolItemInstructionData,
			[
				template,
				opening,
				bundle,
				prize_pool,
				prize_pool_item,
				recipient,
				rent_refund,
				tree_config,
				merkle_tree,
				bubblegum_program,
				log_wrapper,
				compression_program,
				system_program
			],
			ClaimStrandedPrizePoolItemIx {
				asset_index: 6,
				root: [1; 32],
				data_hash: [2; 32],
				creator_hash: [3; 32],
				nonce: 4,
				index: 5,
				metadata: &[],
			},
			|data| {
				data.asset_index = 6;
				data.root = [1; 32];
				data.data_hash = [2; 32];
				data.creator_hash = [3; 32];
				data.nonce = 4.into();
				data.index = 5.into();
			}
		);
		assert_proof_bounds!(cpi);
	}

	/// The pool wrappers own their proof slice, so bounds are set per value.
	macro_rules! assert_wrapper_bounds {
		($cpi:ident) => {{
			let program_view = program();
			let program = ProgramAccount::try_new(&program_view).expect("program");
			assert_eq!($cpi.invoke(&program), Ok(()));
			let at_limit = tail(PROOF_LIMIT);
			let mut bounded = $cpi;
			bounded.proof_accounts = &at_limit;
			assert_eq!(bounded.invoke(&program), Ok(()));
			let over_limit = tail(PROOF_LIMIT + 1);
			let mut oversized = $cpi;
			oversized.proof_accounts = &over_limit;
			assert_eq!(
				oversized.invoke(&program),
				Err(ProgramError::InvalidArgument)
			);
		}};
	}

	#[test]
	fn deposit_prize_pool_item() {
		let cpi = matches_client!(
			DepositPrizePoolItemWithProof => DepositPrizePoolItem,
			DepositPrizePoolItemInstructionData,
			[
				authority,
				template,
				bundle,
				prize_pool,
				prize_pool_item,
				tree_config,
				merkle_tree,
				bubblegum_program,
				log_wrapper,
				compression_program,
				system_program
			],
			DepositPrizePoolItemIx {
				root: [1; 32],
				data_hash: [2; 32],
				creator_hash: [3; 32],
				nonce: 4,
				index: 5,
			},
			|data| {
				data.root = [1; 32];
				data.data_hash = [2; 32];
				data.creator_hash = [3; 32];
				data.nonce = 4.into();
				data.index = 5.into();
			},
			proof_accounts
		);
		assert_wrapper_bounds!(cpi);
	}

	#[test]
	fn claim_prize_pool_item() {
		let cpi = matches_client!(
			ClaimPrizePoolItemWithProof => ClaimPrizePoolItem,
			ClaimPrizePoolItemInstructionData,
			[
				template,
				opening,
				bundle,
				prize_pool,
				prize_pool_item,
				recipient,
				rent_refund,
				tree_config,
				merkle_tree,
				bubblegum_program,
				log_wrapper,
				compression_program,
				system_program
			],
			ClaimPrizePoolItemIx {
				asset_index: 6,
				root: [1; 32],
				data_hash: [2; 32],
				creator_hash: [3; 32],
				nonce: 4,
				index: 5,
				metadata: &[],
			},
			|data| {
				data.asset_index = 6;
				data.root = [1; 32];
				data.data_hash = [2; 32];
				data.creator_hash = [3; 32];
				data.nonce = 4.into();
				data.index = 5.into();
			},
			proof_accounts
		);
		assert_wrapper_bounds!(cpi);
	}

	#[test]
	fn reclaim_prize_pool_item() {
		let cpi = matches_client!(
			ReclaimPrizePoolItemWithProof => ReclaimPrizePoolItem,
			ReclaimPrizePoolItemInstructionData,
			[
				authority,
				template,
				box_mint,
				bundle,
				prize_pool,
				prize_pool_item,
				tree_config,
				merkle_tree,
				bubblegum_program,
				log_wrapper,
				compression_program,
				system_program
			],
			ReclaimPrizePoolItemIx {
				pool_index: 6,
				root: [1; 32],
				data_hash: [2; 32],
				creator_hash: [3; 32],
				nonce: 4,
				index: 5,
				metadata: &[],
			},
			|data| {
				data.pool_index = 6.into();
				data.root = [1; 32];
				data.data_hash = [2; 32];
				data.creator_hash = [3; 32];
				data.nonce = 4.into();
				data.index = 5.into();
			},
			proof_accounts
		);
		assert_wrapper_bounds!(cpi);
	}

	#[test]
	fn read_only_view_in_a_writable_slot_is_rejected() {
		let readonly = account([1; 32], false, false);
		let writable = view(2);
		let cpi = ClaimCompressedNftPrize {
			template: writable,
			opening: &readonly,
			bundle: writable,
			recipient: writable,
			tree_config: writable,
			merkle_tree: writable,
			bubblegum_program: writable,
			log_wrapper: writable,
			compression_program: writable,
			system_program: writable,
			ix: ClaimCompressedNftPrizeIx {
				asset_index: 0,
				root: [0; 32],
				data_hash: [0; 32],
				creator_hash: [0; 32],
				nonce: 0,
				index: 0,
			},
		};
		let program_view = program();
		let program = ProgramAccount::try_new(&program_view).expect("program");
		assert_eq!(
			cpi.invoke_with_proof(&program, &[]),
			Err(ProgramError::InvalidAccountData)
		);
	}
}

#![no_std]

extern crate alloc;

pub mod generated;
pub mod proof_cpi;
pub mod remaining_cpi;
pub use generated::*;
pub use proof_cpi::*;

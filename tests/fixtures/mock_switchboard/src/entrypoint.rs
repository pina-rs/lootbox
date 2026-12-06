use pina::*;

use crate::*;

// This fixture is deployed into every runtime that hosts the journeys,
// including the benchmark base harness (Pina 0.25 / Surfpool 1.7), which does
// not activate SIMD-0449. Use the legacy entrypoint so one artifact loads
// everywhere; the lootbox program under test still exercises Pina 0.26's
// default direct-pointer entrypoint.
nostd_entrypoint_legacy!(process_instruction);

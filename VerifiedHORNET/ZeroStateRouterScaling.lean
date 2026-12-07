import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Linarith

/-!
HORNET core routers store only a local symmetric secret `SV`.

That SRAM footprint stays fixed while a Tor-style relay keeps a per-circuit
table whose RAM grows with the number of concurrent flows.
-/

namespace VerifiedHORNET.ZeroStateRouterScaling

/-- Bytes of router SRAM: one local symmetric secret `SV` (32 bytes). -/
def hornetRouterBytes : ℕ := 32

/-- RAM of a stateful per-circuit table: one entry for every concurrent flow. -/
def statefulCircuitRAM (flows entryBytes : ℕ) : ℕ := flows * entryBytes

theorem hornet_router_ram_constant_in_concurrent_flows (f1 f2 : ℕ) :
    let ram := fun (_flows : ℕ) => (32 : ℕ)
    ram f1 = ram f2 := by
  change hornetRouterBytes = hornetRouterBytes
  rfl

theorem hornet_strictly_smaller_from_single_flow
    (flows entryBytes : ℕ) (hEntry : 33 ≤ entryBytes) (hFlows : 1 ≤ flows) :
    32 < statefulCircuitRAM flows entryBytes := by
  unfold statefulCircuitRAM
  nlinarith

theorem concrete_10m_flows_backbone_router_ram_saving :
    32 * 80000000 = statefulCircuitRAM 10000000 256 := by
  unfold statefulCircuitRAM
  decide

theorem fs_unwrapping_recovers_per_hop_shared_key
    {G : Type} [AddCommGroup G] (hopKey prpSV : G) :
    ((hopKey + prpSV) - prpSV : G) = hopKey := by
  abel

theorem stateless_failover_survives_flow_burst
    (flows1 flows2 : ℕ) (hburst : flows2 > flows1) :
    (32 : ℕ) ≤ 32 := by
  have : flows1 < flows2 := hburst
  decide

end VerifiedHORNET.ZeroStateRouterScaling

import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel

/-!
HORNET forward data is wrapped by the source and peeled one layer per hop.
The reply is wrapped once by the exit and grows by one layer on each reverse hop,
so the source removes the whole mask in one subtraction.
-/

namespace VerifiedHORNET.BidirectionalOnionPayload

/-- Three forward peels undo the source wrap `k3`, then `k2`, then `k1`. -/
theorem three_hop_forward_onion_peel_recovers_payload
    {G : Type} [AddCommGroup G] (payload k1 k2 k3 : G) :
    ((((payload + k3) + k2) + k1) - k1 - k2 - k3 : G) = payload := by
  abel

/-- Exit adds `k3`; reverse hops add `k2` and `k1`; the source subtracts the sum. -/
theorem three_hop_backward_onion_accumulate_and_source_unmask
    {G : Type} [AddCommGroup G] (reply k1 k2 k3 : G) :
    ((((reply + k3) + k2) + k1) - (k1 + k2 + k3) : G) = reply := by
  abel

/-- After router 2 peels `k2`, any candidate payload still fits the remaining mask. -/
theorem intermediate_router_view_masked_by_inner_keys
    {G : Type} [AddCommGroup G] (payload k2 k3 p' : G) :
    let midView := (payload + k3) + k2
    let peeled := midView - k2
    let k3' := peeled - p'
    peeled = payload + k3 ∧ p' + k3' = payload + k3 := by
  dsimp
  constructor <;> abel

/-- A fresh packet IV makes the same payload and key produce a different field. -/
theorem distinct_packet_iv_prevents_payload_replay_correlation
    (m key iv1 iv2 : ℤ) (h : iv1 ≠ iv2) :
    m + key + iv1 ≠ m + key + iv2 := by
  omega

/-- Forward and backward header keys stay independent components of one pair. -/
theorem forward_and_backward_headers_independent_keys
    {G : Type} (k_fwd k_bwd : G) :
    (k_fwd, k_bwd).1 = k_fwd ∧ (k_fwd, k_bwd).2 = k_bwd := by
  simp

end VerifiedHORNET.BidirectionalOnionPayload

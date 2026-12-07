import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel

/-!
HORNET shrinking-header hop-position leak and unauthenticated bit-flip tagging.

HORNET (Chen, Asoni, Barrera, Danezis, Perrig, ACM CCS 2015) pads the anonymous
header to a fixed length and authenticates each hop with a per-hop MAC. A naive
shrinking header leaks remaining hop distance to a passive observer, and an
unauthenticated stream cipher lets a colluding entry and exit link a client by
an additive tag.
-/

namespace VerifiedHORNET.HORNETSoundnessExtractor

/-- Byte length of an unpadded header that shrinks by one forwarding segment per hop. -/
def naiveHeaderBytes (remainingHops fsBytes : ℕ) : ℕ := remainingHops * fsBytes

/-- A 16-byte segment one hop from the destination is 16 B; five hops away is 80 B. -/
theorem unpadded_shrinking_header_leaks_remaining_hop_distance :
    naiveHeaderBytes 1 16 ≠ naiveHeaderBytes 5 16 := by
  decide

/-- Entry injects `tag`; after the exit peels its key the payload is `m + tag`. -/
theorem unauthenticated_stream_cipher_allows_colluding_entry_exit_tagging_attack
    {G : Type} [AddCommGroup G] (m k1 k2 k3 tag : G) :
    ((((m + k3 + k2 + k1) - k1 + tag) - k2) - k3) = m + tag := by
  abel

/-- A nonzero per-hop MAC key rejects a nonzero additive tag on the ciphertext. -/
theorem per_hop_mac_rejects_tagged_ciphertext_at_next_hop
    (macKey ct tag : ℤ) (hmk : macKey ≠ 0) (htag : tag ≠ 0) :
    macKey * (ct + tag) ≠ macKey * ct := by
  intro h
  have hcancel := mul_left_cancel₀ hmk h
  exact htag (by omega)

/-- An FS whose expiry is strictly before the current time cannot be replayed. -/
theorem expired_fs_timestamp_blocks_replay (curTime expTime : ℕ) (h : curTime > expTime) :
    ¬(curTime ≤ expTime) := by
  omega

end VerifiedHORNET.HORNETSoundnessExtractor

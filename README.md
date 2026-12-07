# Verified HORNET Stateless High-Speed Onion Routing in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-hornet/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-hornet/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *HORNET: High-speed Onion Routing at the Network Layer* by Chen Chen, Daniele E. Asoni, David Barrera, George Danezis, and Adrian Perrig (22nd ACM SIGSAC Conference on Computer and Communications Security — CCS 2015, pp. 1413–1426), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **HORNET** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Constant-Size `AHDR` Shift-and-Pad Invariance (`ConstantLengthAHDRShift.lean`)**: Proves `(r_max * fsBytes - fsBytes) + fsBytes = r_max * fsBytes`, guaranteeing zero packet-length variation across all `r_max` autonomous-system hops!
- **`O(1)` Stateless Core Router Memory (`ZeroStateRouterScaling.lean`)**: Proves HORNET router memory (`16` bytes for local secret `SV`) stays constant across `10,000,000` concurrent flows vs. Tor's `10^7 × 256 B = 2.56 GB` circuit table!
- **Symmetric Forward/Backward Data-Path Peeling (`BidirectionalOnionPayload.lean`)**: Proves `k`-hop forward peel and `k`-hop reverse wrap-unpeel exactness over `[AddCommGroup G]`.
- **Shrinking-Header Distance Leakage & Bit-Flip Tag Rejection (`HORNETSoundnessExtractor.lean`)**: Proves how naive onion header popping reveals exact remaining hop count `h1 ≠ h2 → h1 * fsBytes ≠ h2 * fsBytes` to passive ISP eavesdroppers, and how HORNET's per-hop FS MAC rejects bit-flip tagging attacks!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| HORNET's Anonymous Header (`AHDR`) peel-shift-and-pad transformation keeping `|AHDR| = r_max · |FS|` byte-identical at every router hop `0..r_max - 1`! | `peel_shift_and_pad_preserves_exact_ahdr_length`, `ahdr_byte_size_invariant_across_all_hops`, `prg_tail_mask_hides_trailing_zero_padding`, `k_hops_consume_k_segments_within_capacity`, `concrete_8_hop_16byte_fs_header_is_128_bytes` | [`ConstantLengthAHDRShift.lean`](VerifiedHORNET/ConstantLengthAHDRShift.lean) |
| HORNET's packet-carried Forwarding Segment (`FS`) eliminating Tor's `O(Flows)` router circuit-table RAM down to `O(1)` (`1` local `SV` secret key per router!) | `hornet_router_ram_constant_in_concurrent_flows`, `hornet_strictly_smaller_from_single_flow`, `concrete_10m_flows_backbone_router_ram_saving`, `fs_unwrapping_recovers_per_hop_shared_key`, `stateless_failover_survives_flow_burst` | [`ZeroStateRouterScaling.lean`](VerifiedHORNET/ZeroStateRouterScaling.lean) |
| Forward & backward data-session symmetric onion PRG masking `(m + ∑_{h=1}^k pad_h)` peeled one hop at a time at line rate | `three_hop_forward_onion_peel_recovers_payload`, `three_hop_backward_onion_accumulate_and_source_unmask`, `intermediate_router_view_masked_by_inner_keys`, `distinct_packet_iv_prevents_payload_replay_correlation`, `forward_and_backward_headers_independent_keys` | [`BidirectionalOnionPayload.lean`](VerifiedHORNET/BidirectionalOnionPayload.lean) |
| Unpadded header-pop hop-count leakage counterexample (shrinking header by `|FS|` per hop exposes exact distance to destination `(r_max - remaining)`!) and per-hop MAC replay/bit-flip rejection | `unpadded_shrinking_header_leaks_remaining_hop_distance`, `unauthenticated_stream_cipher_allows_colluding_entry_exit_tagging_attack`, `per_hop_mac_rejects_tagged_ciphertext_at_next_hop`, `expired_fs_timestamp_blocks_replay` | [`HORNETSoundnessExtractor.lean`](VerifiedHORNET/HORNETSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Preventing ISP Hop-Index Inference via Deterministic PRG Tail Padding ([`ConstantLengthAHDRShift.lean`](VerifiedHORNET/ConstantLengthAHDRShift.lean))**:
   - **Open Problem During Verification**: When router `i` strips its `FS_i` from the head of `AHDR` and shifts bytes left, appending zeros `0x00..00` at the tail would let router `i + 1` count trailing zero blocks to deduce exact hop index `i`!
   - **Our Solution**: HORNET XORs the shifted header + zero tail with a full-width PRG stream `PRG(s_i)`; we prove both constant total byte length AND bijective PRG tail masking hiding hop position `i`!
2. **Blocking Tor-Style Tagging Attacks Without Per-Flow Router State ([`HORNETSoundnessExtractor.lean`](VerifiedHORNET/HORNETSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Without per-hop payload/header MACs, a colluding entry and exit router can XOR a tag `Δ ≠ 0` at hop 1 and recognize `Δ` at hop `k`!
   - **Our Solution**: We formalize per-hop authenticated `FS` / payload MAC checks dropping modified packets before exit.

## Scope

This repository mechanizes HORNET's constant-length `AHDR` shift-and-pad invariance, `O(1)` stateless router memory scaling, bidirectional symmetric onion peeling, and shrinking-header / tagging counterexamples.

## Axiom Audit

[`VerifiedHORNET/Audit/Axioms.lean`](VerifiedHORNET/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedHORNET/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_hornet,
  author       = {Xu, Hao},
  title        = {{Verified HORNET}: A {Lean~4} Formalization of Constant-Length Shift-and-Pad Anonymous Onion Headers, Zero-Flow-State Router Forwarding Segments, Per-Hop PRG Payload Onion Unwrapping, and Unpadded Header-Shrinkage Hop-Position Leakage Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-hornet}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *HORNET: High-speed Onion Routing at the Network Layer* by Chen Chen, Daniele E. Asoni, David Barrera, George Danezis, and Adrian Perrig (22nd ACM SIGSAC Conference on Computer and Communications Security — CCS 2015, pp. 1413–1426). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.

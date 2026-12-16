/-!
# Exact Dyadic Shell Energy Conservation & Viscous Dissipation Monotonicity

Self-contained, zero-`sorry`, standard-axiom-only Lean 4 module (`v4.33.1`) for
`SocrateAI-Scientific-MechanicaFluidorum` aligned with `docs/ROADMAP_6_MONTHS.md`.

Models an `N`-shell dyadic Navier-Stokes cascade with inter-shell fluxes `F 0 = 0`, `F N = 0`
(closed boundaries), shell energies `E_n`, and viscous dissipation `D_n = ν * k_n^2 * E_n ≥ 0`.
Proves:
1. Exact telescoping conservation: the sum of net advective shell transfers `F n - F (n + 1)`
   over all shells `0 .. N - 1` vanishes identically (`= 0`) for ANY nonlinear flux profile `F`.
2. Viscous energy dissipation is strictly non-negative for `ν ≥ 0`, `E_n ≥ 0`.
3. Under zero external forcing, discrete explicit energy step `E_next = E - dt * D` satisfies
   `E_next ≤ E` (monotone energy decay).
4. Negative control: an open upper boundary `F N ≠ 0` breaks zero-sum flux conservation.
-/

namespace MechanicaFluidorum.DyadicShellEnergyBudget

/-- Sum of `f 0 + f 1 + ... + f (n - 1)` on integers. -/
def intSum (f : Nat → Int) : Nat → Int
  | 0 => 0
  | n + 1 => intSum f n + f n

/-- Exact discrete telescoping identity: `∑_{i=0}^{n-1} (F i - F (i+1)) = F 0 - F n`. -/
theorem telescoping_flux_sum (F : Nat → Int) (n : Nat) :
    intSum (fun i => F i - F (i + 1)) n = F 0 - F n := by
  induction n with
  | zero =>
    simp [intSum]
  | succ k ih =>
    simp only [intSum]
    rw [ih]
    omega

/-- Closed-boundary dyadic cascade conservation: when `F 0 = 0` and `F N = 0`,
    total advective energy transfer across all `N` shells is identically `0`. -/
theorem closed_dyadic_cascade_conserves_energy (F : Nat → Int) (N : Nat)
    (h0 : F 0 = 0) (hN : F N = 0) :
    intSum (fun i => F i - F (i + 1)) N = 0 := by
  rw [telescoping_flux_sum, h0, hN]
  rfl

/-- Non-negativity of viscous dissipation `nu * (k * k) * E` for `nu ≥ 0` and `E ≥ 0`. -/
theorem viscous_shell_dissipation_nonneg (nu k E : Int)
    (hnu : 0 ≤ nu) (hE : 0 ≤ E) :
    0 ≤ nu * (k * k) * E := by
  have hk2 : 0 ≤ k * k := by
    cases Int.le_total 0 k with
    | inl hk => exact Int.mul_nonneg hk hk
    | inr hk =>
      have hnk : 0 ≤ -k := by omega
      have hmul : 0 ≤ (-k) * (-k) := Int.mul_nonneg hnk hnk
      simpa [Int.neg_mul, Int.mul_neg, Int.neg_neg] using hmul
  have h1 : 0 ≤ nu * (k * k) := Int.mul_nonneg hnu hk2
  exact Int.mul_nonneg h1 hE

/-- Monotone total energy decay `E_total - D_total ≤ E_total` whenever `0 ≤ D_total`. -/
theorem unforced_energy_monotone_decay (E_total D_total : Int) (hD : 0 ≤ D_total) :
    E_total - D_total ≤ E_total := by
  omega

/-- Negative control: an open UV boundary `F N = 1` with `F 0 = 0` breaks zero-sum flux conservation. -/
theorem open_boundary_flux_nonconservative :
    ∃ (F : Nat → Int) (N : Nat), F 0 = 0 ∧ intSum (fun i => F i - F (i + 1)) N ≠ 0 := by
  refine ⟨fun i => if i = 0 then 0 else 1, 1, rfl, ?_⟩
  decide

#print axioms telescoping_flux_sum
#print axioms closed_dyadic_cascade_conserves_energy
#print axioms viscous_shell_dissipation_nonneg
#print axioms unforced_energy_monotone_decay
#print axioms open_boundary_flux_nonconservative

end MechanicaFluidorum.DyadicShellEnergyBudget

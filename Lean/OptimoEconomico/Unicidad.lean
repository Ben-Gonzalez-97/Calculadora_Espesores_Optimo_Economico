/-
# Criterio de unicidad: el umbral `h·r/k ≥ (n + √(n²+2n))/2`

Variables adimensionales: `x = h·ρ/k` (Biot local), `b = h·r/k` (Biot del cuerpo).
`ψ(x) = S·R²/R'` es (salvo constantes positivas) el lado izquierdo de la ecuación de la tesis.

* Cilindro (n = 1): `ψ(x) = x·(x·ln(x/b) + 1)² / (x − 1)`
* Esfera   (n = 2): `ψ(x) = x⁵·(1/b − 1/x + 1/x²)² / (x − 2)`

Se demuestra la derivada exacta de `ψ` en el borde `x = b` (espesor cero) y su signo:
`ψ'(b) ≥ 0 ⇔ 2b² − 2nb − n ≥ 0 ⇔ b ≥ (n + √(n²+2n))/2`.
Si `b` está por debajo del umbral, `ψ` empieza DECRECIENDO, y como `ψ → ∞` hay objetivos
`(K/Cm)ΔT` con dos raíces: la menor es un máximo del costo.
-/
import OptimoEconomico.Cilindro
import OptimoEconomico.Esfera

open Set

namespace OptimoEconomico.Unicidad

noncomputable def psiCil (b x : ℝ) : ℝ := x * (x * Real.log (x / b) + 1) ^ 2 / (x - 1)

noncomputable def psiEsf (b x : ℝ) : ℝ := x ^ 5 * (1 / b - 1 / x + 1 / x ^ 2) ^ 2 / (x - 2)

/-- Derivada de `ψ` del cilindro en el borde: `ψ'(b) = (2b² − 2b − 1)/(b − 1)²`. -/
theorem psiCil_deriv {b : ℝ} (hb : 1 < b) :
    HasDerivAt (psiCil b) ((2 * b ^ 2 - 2 * b - 1) / (b - 1) ^ 2) b := by
  have hb0 : b ≠ 0 := by positivity
  have hb1 : b - 1 ≠ 0 := by linarith
  have hx : HasDerivAt (fun x : ℝ => x / b) (1 / b) b := (hasDerivAt_id' b).div_const b
  have hl := hx.log (by simp [hb0])
  have hA := ((hasDerivAt_id' b).mul hl).add_const 1
  have hN := (hasDerivAt_id' b).mul (hA.pow 2)
  have hD : HasDerivAt (fun x : ℝ => x - 1) 1 b := (hasDerivAt_id' b).sub_const 1
  have := hN.div hD hb1
  convert this using 1
  simp [div_self hb0, Real.log_one]
  field_simp
  try ring

/-- Derivada de `ψ` de la esfera en el borde: `ψ'(b) = (2b² − 4b − 2)/(b − 2)²`. -/
theorem psiEsf_deriv {b : ℝ} (hb : 2 < b) :
    HasDerivAt (psiEsf b) ((2 * b ^ 2 - 4 * b - 2) / (b - 2) ^ 2) b := by
  have hb0 : b ≠ 0 := by positivity
  have hb2 : b - 2 ≠ 0 := by linarith
  have h1 : HasDerivAt (fun x : ℝ => 1 / b - 1 / x + 1 / x ^ 2)
      (-(-(1:ℝ) / b ^ 2) + (-(2 * b) / (b ^ 2) ^ 2)) b := by
    have a := ((hasDerivAt_id' b).inv hb0).const_sub (1 / b)
    have c := (hasDerivAt_pow 2 b).inv (pow_ne_zero 2 hb0)
    convert a.add c using 1 <;> first
      | (funext x; simp only [Pi.add_apply, Pi.inv_apply, Pi.pow_apply]; ring)
      | (simp only [Pi.mul_apply, Pi.pow_apply]; norm_num; field_simp; ring)
      | (field_simp; try ring)
  have hN := ((hasDerivAt_id' b).pow 5).mul (h1.pow 2)
  have hD : HasDerivAt (fun x : ℝ => x - 2) 1 b := (hasDerivAt_id' b).sub_const 2
  have := hN.div hD hb2
  convert this using 1 <;> first
    | (funext x; simp [psiEsf])
    | (simp only [Pi.mul_apply, Pi.pow_apply]; norm_num; field_simp; ring)

/-- Signo en el cilindro: `ψ'(b) ≥ 0 ⇔ b ≥ (1 + √3)/2 ≈ 1,366`. -/
theorem psiCil_umbral {b : ℝ} (hb : 1 < b) :
    0 ≤ (2 * b ^ 2 - 2 * b - 1) / (b - 1) ^ 2 ↔ (1 + Real.sqrt 3) / 2 ≤ b := by
  have hs := Real.sq_sqrt (show (0:ℝ) ≤ 3 by norm_num)
  have hs0 := Real.sqrt_nonneg 3
  rw [div_nonneg_iff]
  constructor
  · rintro (⟨h, -⟩ | ⟨-, h⟩)
    · nlinarith [sq_nonneg (Real.sqrt 3 - 1)]
    · nlinarith [sq_nonneg (b - 1)]
  · intro h
    left
    exact ⟨by nlinarith, sq_nonneg _⟩

/-- Signo en la esfera: `ψ'(b) ≥ 0 ⇔ b ≥ 1 + √2 ≈ 2,414`. -/
theorem psiEsf_umbral {b : ℝ} (hb : 2 < b) :
    0 ≤ (2 * b ^ 2 - 4 * b - 2) / (b - 2) ^ 2 ↔ 1 + Real.sqrt 2 ≤ b := by
  have hs := Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)
  have hs0 := Real.sqrt_nonneg 2
  rw [div_nonneg_iff]
  constructor
  · rintro (⟨h, -⟩ | ⟨-, h⟩)
    · nlinarith [sq_nonneg (Real.sqrt 2 - 1)]
    · nlinarith [sq_nonneg (b - 2)]
  · intro h
    left
    exact ⟨by nlinarith, sq_nonneg _⟩

/-! ## Suficiencia: por encima del umbral la raíz es única y es el mínimo global -/

theorem psiCil_hasDerivAt {b x : ℝ} (hb : 0 < b) (hx : 1 < x) :
    HasDerivAt (psiCil b) ((x * Real.log (x / b) + 1) *
      (2 * x * (x - 1) * (Real.log (x / b) + 1) - (x * Real.log (x / b) + 1)) / (x - 1) ^ 2) x := by
  have hx0 : x ≠ 0 := by linarith
  have hx1 : x - 1 ≠ 0 := by linarith
  have hb0 : b ≠ 0 := hb.ne'
  have hxb : x / b ≠ 0 := div_ne_zero hx0 hb0
  have hl := ((hasDerivAt_id' x).div_const b).log hxb
  have hA := ((hasDerivAt_id' x).mul hl).add_const 1
  have hN := (hasDerivAt_id' x).mul (hA.pow 2)
  have hD : HasDerivAt (fun x : ℝ => x - 1) 1 x := (hasDerivAt_id' x).sub_const 1
  have := hN.div hD hx1
  convert this using 1
  simp only [Pi.mul_apply, Pi.pow_apply]
  field_simp
  ring

theorem gCil_pos {b x : ℝ} (hb1 : 1 < b) (hb : 0 ≤ 2 * b ^ 2 - 2 * b - 1) (hx : b < x) :
    0 < 2 * x * (x - 1) * (Real.log (x / b) + 1) - (x * Real.log (x / b) + 1) := by
  have hb0 : 0 < b := by linarith
  have hxb : 0 < x / b := div_pos (by linarith) hb0
  have hL0 : 0 < Real.log (x / b) := Real.log_pos ((one_lt_div hb0).mpr hx)
  have hLle : Real.log (x / b) ≤ x / b - 1 := Real.log_le_sub_one_of_pos hxb
  have hLb : Real.log (x / b) * b ≤ x - b := by
    have := mul_le_mul_of_nonneg_right hLle hb0.le
    rwa [sub_mul, div_mul_cancel₀ _ hb0.ne', one_mul] at this
  set L := Real.log (x / b)
  have hLx : L < x - b := by nlinarith
  have hx1 : 1 < x := by linarith
  -- g = (2x² − 2x − 1) + L·x·(2x − 3)
  by_cases h3 : 3 ≤ 2 * x
  · nlinarith [mul_nonneg hL0.le (mul_nonneg (by linarith : (0:ℝ) ≤ x) (by linarith : (0:ℝ) ≤ 2 * x - 3))]
  · push Not at h3
    have p1 : L * x * (3 - 2 * x) < L * x := by
      have : 0 < L * x * (2 * x - 2) := mul_pos (mul_pos hL0 (by linarith)) (by linarith)
      nlinarith
    have p2 : L * x < (x - b) * x := mul_lt_mul_of_pos_right hLx (by linarith)
    nlinarith

theorem psiCil_strictMonoOn {b : ℝ} (hb : (1 + Real.sqrt 3) / 2 ≤ b) :
    StrictMonoOn (psiCil b) (Ici b) := by
  have hs := Real.sq_sqrt (show (0:ℝ) ≤ 3 by norm_num)
  have hs0 := Real.sqrt_nonneg 3
  have hs1 : 1 < Real.sqrt 3 := by nlinarith
  have hb1 : 1 < b := by linarith
  have hpoly : 0 ≤ 2 * b ^ 2 - 2 * b - 1 := by
    nlinarith [mul_nonneg (sub_nonneg.mpr hb) (by linarith : (0:ℝ) ≤ b - (1 - Real.sqrt 3) / 2)]
  apply strictMonoOn_of_deriv_pos (convex_Ici b)
  · intro x hx
    exact (psiCil_hasDerivAt (by linarith) (by simp at hx; linarith)).continuousAt.continuousWithinAt
  · intro x hx
    rw [interior_Ici] at hx
    have hx' : b < x := hx
    rw [(psiCil_hasDerivAt (by linarith) (by linarith)).deriv]
    have hL0 : 0 ≤ Real.log (x / b) :=
      Real.log_nonneg ((one_le_div (by linarith)).mpr hx'.le)
    have hA : 0 < x * Real.log (x / b) + 1 := by nlinarith
    exact div_pos (mul_pos hA (gCil_pos hb1 hpoly hx')) (pow_pos (by linarith) 2)

/-! ### Esfera: forma polinómica de ψ -/

/-- `φ(x) = x·P(x)²/(x − 2)` con `P(x) = x² − b·x + b`; `ψ_esf = φ / b²`. -/
noncomputable def phiEsf (b x : ℝ) : ℝ := x * (x ^ 2 - b * x + b) ^ 2 / (x - 2)

theorem psiEsf_eq {b x : ℝ} (hb : b ≠ 0) (hx : x ≠ 0) : psiEsf b x = phiEsf b x / b ^ 2 := by
  unfold psiEsf phiEsf
  field_simp

theorem phiEsf_hasDerivAt {b x : ℝ} (hx : 2 < x) :
    HasDerivAt (phiEsf b)
      (2 * (x ^ 2 - b * x + b) * (2 * x ^ 3 - (b + 5) * x ^ 2 + 3 * b * x - b) / (x - 2) ^ 2) x := by
  have hx2 : x - 2 ≠ 0 := by linarith
  have hP : HasDerivAt (fun x : ℝ => x ^ 2 - b * x + b) (2 * x - b) x := by
    have := ((hasDerivAt_pow 2 x).sub ((hasDerivAt_id' x).const_mul b)).add_const b
    convert this using 1; simp
  have hN := (hasDerivAt_id' x).mul (hP.pow 2)
  have hD : HasDerivAt (fun x : ℝ => x - 2) 1 x := (hasDerivAt_id' x).sub_const 2
  have := hN.div hD hx2
  convert this using 1
  simp only [Pi.mul_apply, Pi.pow_apply]
  field_simp
  ring

theorem phiEsf_strictMonoOn {b : ℝ} (hb : 1 + Real.sqrt 2 ≤ b) :
    StrictMonoOn (phiEsf b) (Ici b) := by
  have hs := Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)
  have hs0 := Real.sqrt_nonneg 2
  have hs1 : 1 < Real.sqrt 2 := by nlinarith
  have hb2 : 2 < b := by linarith
  have hpoly : 0 ≤ b ^ 2 - 2 * b - 1 := by
    nlinarith [mul_nonneg (sub_nonneg.mpr hb) (by linarith : (0:ℝ) ≤ b - 1 + Real.sqrt 2)]
  apply strictMonoOn_of_deriv_pos (convex_Ici b)
  · intro x hx
    exact (phiEsf_hasDerivAt (b := b) (by simp at hx; linarith)).continuousAt.continuousWithinAt
  · intro x hx
    rw [interior_Ici] at hx
    have hx' : b < x := hx
    rw [(phiEsf_hasDerivAt (by linarith)).deriv]
    have hP : 0 < x ^ 2 - b * x + b := by nlinarith
    have hq : 0 < 2 * x ^ 2 + x * b + b ^ 2 - 5 * x - 2 * b := by
      nlinarith [mul_pos (by linarith : (0:ℝ) < x) (by linarith : (0:ℝ) < 2 * x + b - 5),
        mul_pos (by linarith : (0:ℝ) < b) (by linarith : (0:ℝ) < b - 2)]
    have hH : 0 < 2 * x ^ 3 - (b + 5) * x ^ 2 + 3 * b * x - b := by
      have e1 : 2 * x ^ 3 - (b + 5) * x ^ 2 + 3 * b * x - b
          = b * (b ^ 2 - 2 * b - 1) + (x - b) * (2 * x ^ 2 + x * b + b ^ 2 - 5 * x - 2 * b) := by
        ring
      rw [e1]
      nlinarith [mul_pos (sub_pos.mpr hx') hq, mul_nonneg (by linarith : (0:ℝ) ≤ b) hpoly]
    exact div_pos (mul_pos (mul_pos two_pos hP) hH) (pow_pos (by linarith) 2)

/-! ### Lema general: signo de la derivada ⇒ mínimo global -/

/-- Si `f' ≤ 0` en `[0, e₀)` y `f' ≥ 0` en `(e₀, ∞)`, entonces `e₀` minimiza `f` en `[0, ∞)`. -/
theorem minimo_de_signo {f f' : ℝ → ℝ} {e₀ : ℝ} (he₀ : 0 ≤ e₀)
    (hd : ∀ e, 0 ≤ e → HasDerivAt f (f' e) e)
    (hneg : ∀ e, 0 ≤ e → e < e₀ → f' e ≤ 0)
    (hpos : ∀ e, e₀ < e → 0 ≤ f' e) :
    ∀ e, 0 ≤ e → f e₀ ≤ f e := by
  intro e he
  have hcont : ContinuousOn f (Ici 0) := fun x hx => (hd x hx).continuousAt.continuousWithinAt
  rcases le_total e e₀ with h | h
  · have hanti : AntitoneOn f (Icc 0 e₀) := by
      apply antitoneOn_of_deriv_nonpos (convex_Icc 0 e₀) (hcont.mono Icc_subset_Ici_self)
      · intro x hx
        rw [interior_Icc] at hx
        exact (hd x hx.1.le).differentiableAt.differentiableWithinAt
      · intro x hx
        rw [interior_Icc] at hx
        rw [(hd x hx.1.le).deriv]
        exact hneg x hx.1.le hx.2
    exact hanti ⟨he, h⟩ ⟨he₀, le_rfl⟩ h
  · have hmono : MonotoneOn f (Ici e₀) := by
      apply monotoneOn_of_deriv_nonneg (convex_Ici e₀) (hcont.mono (Ici_subset_Ici.mpr he₀))
      · intro x hx
        rw [interior_Ici] at hx
        have hx' : e₀ < x := hx
        exact (hd x (by linarith)).differentiableAt.differentiableWithinAt
      · intro x hx
        rw [interior_Ici] at hx
        have hx' : e₀ < x := hx
        rw [(hd x (by linarith)).deriv]
        exact hpos x hx'
    exact hmono (le_refl e₀) (show e₀ ≤ e from h) h

/-! ### Cilindro en variables físicas -/

section Cil
open OptimoEconomico.Cilindro Real
variable {Cm K L ΔT k h r : ℝ}

theorem cil_ladoIzq_eq (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e)
    (hc : k < h * (e + r)) :
    ladoIzq k h r e = k / h ^ 2 * psiCil (h * r / k) (h * (e + r) / k) := by
  have hk0 := hk.ne'
  have hh0 := hh.ne'
  have hr0 := hr.ne'
  have hρ : e + r ≠ 0 := by linarith
  have hD : h * (e + r) - k ≠ 0 := by linarith
  have hlog : h * (e + r) / k / (h * r / k) = (e + r) / r := by field_simp
  unfold ladoIzq A psiCil
  rw [hlog]
  have hD' : h * (e + r) / k - 1 ≠ 0 := by
    rw [div_sub_one hk0]; exact div_ne_zero hD hk0
  field_simp

/-- `b = h·r/k ≥ (1+√3)/2` implica `h·r > k`: el tubo ya está por encima del radio crítico. -/
theorem cil_sobre_critico (hk : 0 < k) (hb : (1 + Real.sqrt 3) / 2 ≤ h * r / k) : k < h * r := by
  have hs := Real.sq_sqrt (show (0:ℝ) ≤ 3 by norm_num)
  have hs1 : 1 < Real.sqrt 3 := by nlinarith [Real.sqrt_nonneg 3]
  have : 1 < h * r / k := by linarith
  rwa [one_lt_div hk] at this

/-- **Suficiencia del umbral (cilindro).** Si `h·r/k ≥ (1+√3)/2`, el lado izquierdo de la
ecuación de la tesis es estrictamente creciente en `e ≥ 0`. -/
theorem cil_ladoIzq_strictMonoOn (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : (1 + Real.sqrt 3) / 2 ≤ h * r / k) :
    StrictMonoOn (ladoIzq k h r) (Ici 0) := by
  have hcr := cil_sobre_critico hk hb
  intro e₁ he₁ e₂ he₂ h12
  have he₁' : (0:ℝ) ≤ e₁ := he₁
  have he₂' : (0:ℝ) ≤ e₂ := he₂
  have hc₁ : k < h * (e₁ + r) := by nlinarith
  have hc₂ : k < h * (e₂ + r) := by nlinarith
  rw [cil_ladoIzq_eq hk hh hr he₁' hc₁, cil_ladoIzq_eq hk hh hr he₂' hc₂]
  apply mul_lt_mul_of_pos_left _ (div_pos hk (pow_pos hh 2))
  apply psiCil_strictMonoOn hb
  · show h * r / k ≤ h * (e₁ + r) / k
    gcongr; linarith
  · show h * r / k ≤ h * (e₂ + r) / k
    gcongr; linarith
  · gcongr

/-- `Ct'(e)` tiene el signo de `ladoIzq(e) − (K/Cm)·ΔT` (con un factor positivo). -/
theorem cil_dCosto_eq (hCm : 0 < Cm) (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ}
    (he : 0 ≤ e) (hc : k < h * (e + r)) :
    dCosto Cm K L ΔT k h r e = 2 * π * L / A k h r e ^ 2 * (h * k * (h * (e + r) - k) * Cm) *
      (ladoIzq k h r e - K / Cm * ΔT) := by
  have hA := (A_pos hk hh hr he).ne'
  have hD : h * k * (h * (e + r) - k) ≠ 0 := (mul_pos (mul_pos hh hk) (by linarith)).ne'
  have hD2 : h * (e + r) - k ≠ 0 := by linarith
  have := hCm.ne'
  have key : ladoIzq k h r e * (h * k * (h * (e + r) - k)) = (e + r) * A k h r e ^ 2 := by
    unfold ladoIzq; exact div_mul_cancel₀ _ hD
  have inner : Cm * (e + r) * A k h r e ^ 2 - K * ΔT * h * k * (h * (e + r) - k) =
      h * k * (h * (e + r) - k) * Cm * (ladoIzq k h r e - K / Cm * ΔT) := by
    rw [mul_assoc Cm, ← key]
    field_simp
  rw [dCosto_eq hk hh hr he, inner]
  ring

theorem cil_factor_pos (hCm : 0 < Cm) (hL : 0 < L) (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ}
    (he : 0 ≤ e) (hc : k < h * (e + r)) :
    0 < 2 * π * L / A k h r e ^ 2 * (h * k * (h * (e + r) - k) * Cm) :=
  mul_pos (div_pos (mul_pos (mul_pos two_pos Real.pi_pos) hL) (pow_pos (A_pos hk hh hr he) 2))
    (mul_pos (mul_pos (mul_pos hh hk) (by linarith)) hCm)

/-- **Teorema de unicidad (cilindro).** Si `h·r/k ≥ (1+√3)/2` y `e₀ ≥ 0` cumple la ecuación de
la tesis, entonces (1) es la ÚNICA solución en `e ≥ 0` y (2) es el MÍNIMO GLOBAL del costo
en `[0, ∞)`. -/
theorem cil_optimo_unico (hCm : 0 < Cm) (hL : 0 < L) (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : (1 + Real.sqrt 3) / 2 ≤ h * r / k) {e₀ : ℝ} (he₀ : 0 ≤ e₀)
    (hraiz : ladoIzq k h r e₀ = K / Cm * ΔT) :
    (∀ e, 0 ≤ e → ladoIzq k h r e = K / Cm * ΔT → e = e₀) ∧
    (∀ e, 0 ≤ e → costo Cm K L ΔT k h r e₀ ≤ costo Cm K L ΔT k h r e) := by
  have hcr := cil_sobre_critico hk hb
  have hmono := cil_ladoIzq_strictMonoOn hk hh hr hb
  refine ⟨fun e he hE => hmono.injOn he he₀ (hE.trans hraiz.symm), ?_⟩
  apply minimo_de_signo he₀ (fun e he => hasDerivAt_costo hk hh hr he)
  · intro e he hlt
    have hc : k < h * (e + r) := by nlinarith
    rw [cil_dCosto_eq hCm hk hh hr he hc]
    have := hmono he he₀ hlt
    exact mul_nonpos_of_nonneg_of_nonpos (cil_factor_pos hCm hL hk hh hr he hc).le (by linarith)
  · intro e hlt
    have he : 0 ≤ e := by linarith
    have hc : k < h * (e + r) := by nlinarith
    rw [cil_dCosto_eq hCm hk hh hr he hc]
    have := hmono he₀ he hlt
    exact mul_nonneg (cil_factor_pos hCm hL hk hh hr he hc).le (by linarith)

/-- **Cuándo no conviene aislar (cilindro).** Con el umbral, si `(K/Cm)·ΔT ≤ ladoIzq(0)` el
costo es creciente y el óptimo es `e = 0`. -/
theorem cil_no_aislar (hCm : 0 < Cm) (hL : 0 < L) (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : (1 + Real.sqrt 3) / 2 ≤ h * r / k) (hT : K / Cm * ΔT ≤ ladoIzq k h r 0) :
    ∀ e, 0 ≤ e → costo Cm K L ΔT k h r 0 ≤ costo Cm K L ΔT k h r e := by
  have hcr := cil_sobre_critico hk hb
  have hmono := cil_ladoIzq_strictMonoOn hk hh hr hb
  apply minimo_de_signo le_rfl (fun e he => hasDerivAt_costo hk hh hr he)
  · intro e he hlt; linarith
  · intro e hlt
    have he : 0 ≤ e := by linarith
    have hc : k < h * (e + r) := by nlinarith
    rw [cil_dCosto_eq hCm hk hh hr he hc]
    have := hmono (le_refl (0:ℝ)) he hlt
    exact mul_nonneg (cil_factor_pos hCm hL hk hh hr he hc).le (by linarith)

theorem psiCil_cota {b m : ℝ} (hb : 1 < b) (hm : 0 ≤ m) : m + 1 ≤ psiCil b (b * Real.exp m) := by
  have hb0 : 0 < b := by linarith
  have hexp : 1 ≤ Real.exp m := Real.one_le_exp hm
  set x := b * Real.exp m with hx
  have hx1 : 1 < x := by nlinarith
  have hlog : Real.log (x / b) = m := by
    rw [hx, mul_div_cancel_left₀ _ hb0.ne', Real.log_exp]
  unfold psiCil
  rw [hlog, le_div_iff₀ (by linarith)]
  have h1 : 0 ≤ x * m := mul_nonneg (by linarith) hm
  have h2 : m ≤ x * m := by nlinarith
  nlinarith [mul_nonneg h1 (by linarith : (0:ℝ) ≤ x - 1), mul_nonneg h1 h1,
    mul_nonneg (mul_nonneg h1 h1) (by linarith : (0:ℝ) ≤ x)]

theorem cil_continuousOn (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : (1 + Real.sqrt 3) / 2 ≤ h * r / k) : ContinuousOn (ladoIzq k h r) (Ici 0) := by
  have hcr := cil_sobre_critico hk hb
  have hb1 : 1 < h * r / k := by rwa [one_lt_div hk]
  refine ContinuousOn.congr (f := fun e => k / h ^ 2 * psiCil (h * r / k) (h * (e + r) / k)) ?_ ?_
  · intro e he
    have he' : (0:ℝ) ≤ e := he
    have hx : 1 < h * (e + r) / k := by rw [one_lt_div hk]; nlinarith
    have hin : ContinuousAt (fun e : ℝ => h * (e + r) / k) e := by fun_prop
    exact ((psiCil_hasDerivAt (by linarith) hx).continuousAt.comp
      (f := fun e : ℝ => h * (e + r) / k) (x := e) hin).const_mul _
      |>.continuousWithinAt
  · intro e he
    have he' : (0:ℝ) ≤ e := he
    exact cil_ladoIzq_eq hk hh hr he' (by nlinarith)

/-- **Existencia (cilindro).** Con el umbral, si `(K/Cm)·ΔT > ladoIzq(0)` la ecuación tiene
una raíz `e₀ > 0` (que por `cil_optimo_unico` es única y es el mínimo global). -/
theorem cil_existe_raiz (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : (1 + Real.sqrt 3) / 2 ≤ h * r / k) {T : ℝ} (hT : ladoIzq k h r 0 < T) :
    ∃ e₀, 0 < e₀ ∧ ladoIzq k h r e₀ = T := by
  have hcr := cil_sobre_critico hk hb
  have hb1 : 1 < h * r / k := by rwa [one_lt_div hk]
  set m := max 0 (T * h ^ 2 / k)
  have hm0 : 0 ≤ m := le_max_left _ _
  have hmT : T * h ^ 2 / k ≤ m := le_max_right _ _
  have hexp : 1 ≤ Real.exp m := Real.one_le_exp hm0
  set E := r * Real.exp m - r
  have hE0 : 0 ≤ E := by nlinarith
  have hEr : E + r = r * Real.exp m := by ring
  have hxE : h * (E + r) / k = h * r / k * Real.exp m := by rw [hEr]; ring
  have hTE : T < ladoIzq k h r E := by
    rw [cil_ladoIzq_eq hk hh hr hE0 (by nlinarith), hxE]
    have hc := psiCil_cota hb1 hm0
    have hkh : 0 < k / h ^ 2 := div_pos hk (pow_pos hh 2)
    have : T ≤ k / h ^ 2 * m := by
      rw [div_le_iff₀ hk] at hmT
      rw [div_mul_eq_mul_div, le_div_iff₀ (pow_pos hh 2)]
      nlinarith
    nlinarith
  obtain ⟨e₀, ⟨h0, -⟩, hfe⟩ := intermediate_value_Icc hE0
    ((cil_continuousOn hk hh hr hb).mono Icc_subset_Ici_self) ⟨hT.le, hTE.le⟩
  refine ⟨e₀, lt_of_le_of_ne h0 ?_, hfe⟩
  rintro rfl
  exact absurd hfe hT.ne

end Cil

/-! ### Esfera en variables físicas -/

section Esf
open OptimoEconomico.Esfera Real
variable {Cm K ΔT k h r : ℝ}

theorem esf_ladoIzq_eq (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e)
    (hc : 2 * k < h * (e + r)) :
    ladoIzqTesis k h r e = k / h ^ 2 / (h * r / k) ^ 2 * phiEsf (h * r / k) (h * (e + r) / k) := by
  have hk0 := hk.ne'
  have hh0 := hh.ne'
  have hr0 := hr.ne'
  have hρ : e + r ≠ 0 := by linarith
  have hD : h * (e + r) - 2 * k ≠ 0 := by linarith
  have hD' : h * (e + r) / k - 2 ≠ 0 := by
    rw [div_sub' hk0]; exact div_ne_zero (by linarith) hk0
  unfold ladoIzqTesis B phiEsf
  field_simp
  ring

theorem esf_sobre_critico (hk : 0 < k) (hb : 1 + Real.sqrt 2 ≤ h * r / k) : 2 * k < h * r := by
  have hs := Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)
  have hs1 : 1 < Real.sqrt 2 := by nlinarith [Real.sqrt_nonneg 2]
  have : 2 < h * r / k := by linarith
  rwa [lt_div_iff₀ hk] at this

/-- **Suficiencia del umbral (esfera).** Si `h·r/k ≥ 1+√2`, el lado izquierdo de la ecuación
de la tesis es estrictamente creciente en `e ≥ 0`. -/
theorem esf_ladoIzq_strictMonoOn (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : 1 + Real.sqrt 2 ≤ h * r / k) :
    StrictMonoOn (ladoIzqTesis k h r) (Ici 0) := by
  have hcr := esf_sobre_critico hk hb
  intro e₁ he₁ e₂ he₂ h12
  have he₁' : (0:ℝ) ≤ e₁ := he₁
  have he₂' : (0:ℝ) ≤ e₂ := he₂
  have hc₁ : 2 * k < h * (e₁ + r) := by nlinarith
  have hc₂ : 2 * k < h * (e₂ + r) := by nlinarith
  rw [esf_ladoIzq_eq hk hh hr he₁' hc₁, esf_ladoIzq_eq hk hh hr he₂' hc₂]
  apply mul_lt_mul_of_pos_left _ (div_pos (div_pos hk (pow_pos hh 2))
    (pow_pos (div_pos (mul_pos hh hr) hk) 2))
  apply phiEsf_strictMonoOn hb
  · show h * r / k ≤ h * (e₁ + r) / k
    gcongr; linarith
  · show h * r / k ≤ h * (e₂ + r) / k
    gcongr; linarith
  · gcongr

theorem esf_dCosto_eq (hCm : 0 < Cm) (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ}
    (he : 0 ≤ e) (hc : 2 * k < h * (e + r)) :
    dCosto Cm K ΔT k h r e = 4 * π * (e + r) / B k h r e ^ 2 *
      (r ^ 2 * k * h * (h * (e + r) - 2 * k) * Cm) * (ladoIzqTesis k h r e - K / Cm * ΔT) := by
  have hD : r ^ 2 * k * h * (h * (e + r) - 2 * k) ≠ 0 :=
    (mul_pos (mul_pos (mul_pos (pow_pos hr 2) hk) hh) (by linarith)).ne'
  have := hCm.ne'
  have key : ladoIzqTesis k h r e * (r ^ 2 * k * h * (h * (e + r) - 2 * k)) =
      (e + r) * B k h r e ^ 2 := by
    unfold ladoIzqTesis; exact div_mul_cancel₀ _ hD
  have inner : Cm * (e + r) * B k h r e ^ 2 - K * ΔT * h * k * r ^ 2 * (h * (e + r) - 2 * k) =
      r ^ 2 * k * h * (h * (e + r) - 2 * k) * Cm * (ladoIzqTesis k h r e - K / Cm * ΔT) := by
    rw [mul_assoc Cm, ← key]
    field_simp
  rw [dCosto_eq hk hh hr he, inner]
  ring

theorem esf_factor_pos (hCm : 0 < Cm) (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ}
    (he : 0 ≤ e) (hc : 2 * k < h * (e + r)) :
    0 < 4 * π * (e + r) / B k h r e ^ 2 * (r ^ 2 * k * h * (h * (e + r) - 2 * k) * Cm) :=
  mul_pos (div_pos (mul_pos (mul_pos four_pos Real.pi_pos) (by linarith))
      (pow_pos (B_pos hk hh hr he) 2))
    (mul_pos (mul_pos (mul_pos (mul_pos (pow_pos hr 2) hk) hh) (by linarith)) hCm)

/-- **Teorema de unicidad (esfera).** Si `h·r/k ≥ 1+√2` y `e₀ ≥ 0` cumple la ecuación de la
tesis, es la ÚNICA solución en `e ≥ 0` y el MÍNIMO GLOBAL del costo en `[0, ∞)`. -/
theorem esf_optimo_unico (hCm : 0 < Cm) (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : 1 + Real.sqrt 2 ≤ h * r / k) {e₀ : ℝ} (he₀ : 0 ≤ e₀)
    (hraiz : ladoIzqTesis k h r e₀ = K / Cm * ΔT) :
    (∀ e, 0 ≤ e → ladoIzqTesis k h r e = K / Cm * ΔT → e = e₀) ∧
    (∀ e, 0 ≤ e → costo Cm K ΔT k h r e₀ ≤ costo Cm K ΔT k h r e) := by
  have hcr := esf_sobre_critico hk hb
  have hmono := esf_ladoIzq_strictMonoOn hk hh hr hb
  refine ⟨fun e he hE => hmono.injOn he he₀ (hE.trans hraiz.symm), ?_⟩
  apply minimo_de_signo he₀ (fun e he => hasDerivAt_costo hk hh hr he)
  · intro e he hlt
    have hc : 2 * k < h * (e + r) := by nlinarith
    rw [esf_dCosto_eq hCm hk hh hr he hc]
    have := hmono he he₀ hlt
    exact mul_nonpos_of_nonneg_of_nonpos (esf_factor_pos hCm hk hh hr he hc).le (by linarith)
  · intro e hlt
    have he : 0 ≤ e := by linarith
    have hc : 2 * k < h * (e + r) := by nlinarith
    rw [esf_dCosto_eq hCm hk hh hr he hc]
    have := hmono he₀ he hlt
    exact mul_nonneg (esf_factor_pos hCm hk hh hr he hc).le (by linarith)

/-- **Cuándo no conviene aislar (esfera).** -/
theorem esf_no_aislar (hCm : 0 < Cm) (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : 1 + Real.sqrt 2 ≤ h * r / k) (hT : K / Cm * ΔT ≤ ladoIzqTesis k h r 0) :
    ∀ e, 0 ≤ e → costo Cm K ΔT k h r 0 ≤ costo Cm K ΔT k h r e := by
  have hcr := esf_sobre_critico hk hb
  have hmono := esf_ladoIzq_strictMonoOn hk hh hr hb
  apply minimo_de_signo le_rfl (fun e he => hasDerivAt_costo hk hh hr he)
  · intro e he hlt; linarith
  · intro e hlt
    have he : 0 ≤ e := by linarith
    have hc : 2 * k < h * (e + r) := by nlinarith
    rw [esf_dCosto_eq hCm hk hh hr he hc]
    have := hmono (le_refl (0:ℝ)) he hlt
    exact mul_nonneg (esf_factor_pos hCm hk hh hr he hc).le (by linarith)

theorem phiEsf_cota {b m : ℝ} (hb : 2 < b) (hm : 0 ≤ m) :
    b ^ 2 * (m + 1) ≤ phiEsf b (b + m) := by
  unfold phiEsf
  rw [le_div_iff₀ (by linarith)]
  have hP : b * (m + 1) ≤ (b + m) ^ 2 - b * (b + m) + b := by nlinarith
  have hP0 : 0 ≤ b * (m + 1) := by positivity
  have hsq : (b * (m + 1)) ^ 2 ≤ ((b + m) ^ 2 - b * (b + m) + b) ^ 2 := pow_le_pow_left₀ hP0 hP 2
  nlinarith [mul_le_mul_of_nonneg_left hsq (by linarith : (0:ℝ) ≤ b + m),
    mul_nonneg (mul_nonneg (sq_nonneg b) hm) (by linarith : (0:ℝ) ≤ m + 1),
    mul_nonneg (sq_nonneg b) (by linarith : (0:ℝ) ≤ m + 1),
    mul_nonneg (mul_nonneg (sq_nonneg b) (by linarith : (0:ℝ) ≤ m + 1)) (by linarith : (0:ℝ) ≤ m + 1)]

theorem esf_continuousOn (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : 1 + Real.sqrt 2 ≤ h * r / k) : ContinuousOn (ladoIzqTesis k h r) (Ici 0) := by
  have hcr := esf_sobre_critico hk hb
  refine ContinuousOn.congr
    (f := fun e => k / h ^ 2 / (h * r / k) ^ 2 * phiEsf (h * r / k) (h * (e + r) / k)) ?_ ?_
  · intro e he
    have he' : (0:ℝ) ≤ e := he
    have hx : 2 < h * (e + r) / k := by rw [lt_div_iff₀ hk]; nlinarith
    have hin : ContinuousAt (fun e : ℝ => h * (e + r) / k) e := by fun_prop
    exact ((phiEsf_hasDerivAt (b := h * r / k) hx).continuousAt.comp
      (f := fun e : ℝ => h * (e + r) / k) (x := e) hin).const_mul _
      |>.continuousWithinAt
  · intro e he
    have he' : (0:ℝ) ≤ e := he
    exact esf_ladoIzq_eq hk hh hr he' (by nlinarith)

/-- **Existencia (esfera).** Con el umbral, si `(K/Cm)·ΔT > ladoIzq(0)` hay una raíz `e₀ > 0`. -/
theorem esf_existe_raiz (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : 1 + Real.sqrt 2 ≤ h * r / k) {T : ℝ} (hT : ladoIzqTesis k h r 0 < T) :
    ∃ e₀, 0 < e₀ ∧ ladoIzqTesis k h r e₀ = T := by
  have hcr := esf_sobre_critico hk hb
  have hb2 : 2 < h * r / k := by rwa [lt_div_iff₀ hk]
  set b := h * r / k with hbdef
  set m := max 0 (T * h ^ 2 / k)
  have hm0 : 0 ≤ m := le_max_left _ _
  have hmT : T * h ^ 2 / k ≤ m := le_max_right _ _
  set E := k * m / h
  have hE0 : 0 ≤ E := by positivity
  have hxE : h * (E + r) / k = b + m := by
    simp only [E, hbdef]; field_simp; ring
  have hTE : T < ladoIzqTesis k h r E := by
    rw [esf_ladoIzq_eq hk hh hr hE0 (by nlinarith [mul_nonneg hh.le hE0]), hxE]
    have hc := phiEsf_cota hb2 hm0
    have hb0 : 0 < b ^ 2 := by positivity
    have hkh : 0 < k / h ^ 2 / b ^ 2 := by positivity
    have h1 : k / h ^ 2 / b ^ 2 * (b ^ 2 * (m + 1)) = k / h ^ 2 * (m + 1) := by
      field_simp
    have h2 : T < k / h ^ 2 * (m + 1) := by
      rw [div_le_iff₀ hk] at hmT
      rw [div_mul_eq_mul_div, lt_div_iff₀ (pow_pos hh 2)]
      nlinarith
    nlinarith [mul_le_mul_of_nonneg_left hc hkh.le]
  obtain ⟨e₀, ⟨h0, -⟩, hfe⟩ := intermediate_value_Icc hE0
    ((esf_continuousOn hk hh hr hb).mono Icc_subset_Ici_self) ⟨hT.le, hTE.le⟩
  refine ⟨e₀, lt_of_le_of_ne h0 ?_, hfe⟩
  rintro rfl
  exact absurd hfe hT.ne

end Esf

end OptimoEconomico.Unicidad

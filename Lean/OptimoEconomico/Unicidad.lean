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
import Mathlib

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

end OptimoEconomico.Unicidad

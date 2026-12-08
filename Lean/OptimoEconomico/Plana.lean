/-
# Espesor óptimo-económico: pared plana

Notación (por unidad de área `A_s`, que se factoriza y no afecta al óptimo):

* `Cm`  : costo del aislante por unidad de volumen ($/m³)
* `K`   : `C2 * ha * añ * η * 10⁻³`, el factor económico del costo de funcionamiento
* `ΔT`  : `T1 - T2`
* `k`   : conductividad del aislante, `h` : coeficiente de convección
* `e`   : espesor

Costo total (tesis, pág. 56):  `Ct(e) = Cm·e + K·Q(e)`,  con `Q(e) = ΔT / (e/k + 1/h)`.
-/
import Mathlib

namespace OptimoEconomico.Plana

/-- Costo total por unidad de área (se omite el costo fijo de instalación `Ci`,
que no depende de `e` y por tanto no cambia el óptimo). -/
noncomputable def costo (Cm K ΔT k h e : ℝ) : ℝ :=
  Cm * e + K * ΔT / (e / k + 1 / h)

/-- Derivada de `Ct` que aparece en la tesis (pág. 60). -/
noncomputable def dCosto (Cm K ΔT k h e : ℝ) : ℝ :=
  Cm - K * ΔT * k * h ^ 2 / (e * h + k) ^ 2

/-- Espesor óptimo, con la corrección de la pág. 61: `e = √(k·(K/Cm)·ΔT) − k/h`
(en la tesis falta dividir la raíz entre `h`). -/
noncomputable def espesorOptimo (Cm K ΔT k h : ℝ) : ℝ :=
  Real.sqrt (k * (K / Cm) * ΔT) - k / h

variable {Cm K ΔT k h : ℝ}

/-- Forma sin fracciones anidadas del costo. -/
theorem costo_eq (hk : 0 < k) (hh : 0 < h) (e : ℝ) :
    costo Cm K ΔT k h e = Cm * e + K * ΔT * k * h / (e * h + k) := by
  unfold costo
  congr 1
  rw [div_add_div _ _ hk.ne' hh.ne', div_div_eq_mul_div]
  ring

/-- **Paso 1 de la tesis.** `dCosto` es realmente la derivada del costo total. -/
theorem hasDerivAt_costo (hk : 0 < k) (hh : 0 < h) {e : ℝ} (he : 0 < e * h + k) :
    HasDerivAt (costo Cm K ΔT k h) (dCosto Cm K ΔT k h e) e := by
  have hk0 := hk.ne'
  have hh0 := hh.ne'
  have hD0 := he.ne'
  have hden : e / k + 1 / h ≠ 0 := by
    rw [div_add_div _ _ hk0 hh0, mul_one]
    exact div_ne_zero hD0 (mul_ne_zero hk0 hh0)
  have h1 : HasDerivAt (fun x : ℝ => x / k + 1 / h) (1 / k) e :=
    ((hasDerivAt_id' e).div_const k).add_const (1 / h)
  have h2 := ((hasDerivAt_id' e).const_mul Cm).add ((h1.inv hden).const_mul (K * ΔT))
  convert h2 using 1 <;> first
    | (funext x; simp only [costo]; ring)
    | (unfold dCosto; field_simp; ring)

/-- **Paso 2 de la tesis.** El punto estacionario `Ct'(e) = 0` equivale exactamente a la
ecuación de la tesis `(eh + k)² / (k h² ΔT) = K / Cm`. -/
theorem estacionario_iff (hCm : 0 < Cm) (hk : 0 < k) (hh : 0 < h) (hΔT : 0 < ΔT)
    {e : ℝ} (he : 0 < e * h + k) :
    dCosto Cm K ΔT k h e = 0 ↔ (e * h + k) ^ 2 / (k * h ^ 2 * ΔT) = K / Cm := by
  have hZ : k * h ^ 2 * ΔT ≠ 0 := (mul_pos (mul_pos hk (pow_pos hh 2)) hΔT).ne'
  unfold dCosto
  rw [sub_eq_zero, eq_div_iff (pow_pos he 2).ne', div_eq_div_iff hZ hCm.ne']
  constructor <;> intro H <;> linarith

/-- **Paso 3 de la tesis.** Despeje: con `eh + k > 0` la ecuación tiene una única solución,
`espesorOptimo` (tomar la raíz positiva es legítimo). -/
theorem ecuacion_iff_espesorOptimo (hCm : 0 < Cm) (hK : 0 ≤ K) (hk : 0 < k) (hh : 0 < h)
    (hΔT : 0 < ΔT) {e : ℝ} (he : 0 < e * h + k) :
    (e * h + k) ^ 2 / (k * h ^ 2 * ΔT) = K / Cm ↔ e = espesorOptimo Cm K ΔT k h := by
  have hZ : k * h ^ 2 * ΔT ≠ 0 := (mul_pos (mul_pos hk (pow_pos hh 2)) hΔT).ne'
  have hX : 0 ≤ k * (K / Cm) * ΔT := mul_nonneg (mul_nonneg hk.le (div_nonneg hK hCm.le)) hΔT.le
  have hs2 := Real.sq_sqrt hX
  have hs0 := Real.sqrt_nonneg (k * (K / Cm) * ΔT)
  unfold espesorOptimo
  generalize Real.sqrt (k * (K / Cm) * ΔT) = s at hs2 hs0 ⊢
  have hCm0 := hCm.ne'
  have hh0 := hh.ne'
  constructor
  · intro H
    rw [div_eq_div_iff hZ hCm0] at H
    -- (eh+k)² = (s·h)²  y ambos lados son ≥ 0  ⇒  eh + k = s·h
    have hsq : (e * h + k) ^ 2 = (s * h) ^ 2 := by
      rw [mul_pow, hs2]
      field_simp
      linarith
    have := congrArg Real.sqrt hsq
    rw [Real.sqrt_sq he.le, Real.sqrt_sq (mul_nonneg hs0 hh.le)] at this
    field_simp
    linarith
  · intro H
    subst H
    rw [div_eq_div_iff hZ hCm0]
    have hopt : (s - k / h) * h + k = s * h := by field_simp; try ring
    rw [hopt, mul_pow, hs2]
    field_simp
    try ring

/-- **Lo que la tesis no demuestra: que el punto estacionario es un MÍNIMO GLOBAL.**
Para todo espesor admisible `e` (`eh + k > 0`, en particular todo `e ≥ 0`),
`Ct(e_opt) ≤ Ct(e)`. Se basa en la identidad
`Ct(e) − Ct(e_opt) = Cm·(eh + k − s·h)² / (h·(eh + k)) ≥ 0`. -/
theorem minimo_global (hCm : 0 < Cm) (hK : 0 < K) (hk : 0 < k) (hh : 0 < h) (hΔT : 0 < ΔT)
    {e : ℝ} (he : 0 < e * h + k) :
    costo Cm K ΔT k h (espesorOptimo Cm K ΔT k h) ≤ costo Cm K ΔT k h e := by
  have hX : 0 < k * (K / Cm) * ΔT := mul_pos (mul_pos hk (div_pos hK hCm)) hΔT
  have hs := Real.sqrt_pos.mpr hX
  have hs2 := Real.sq_sqrt hX.le
  rw [costo_eq hk hh, costo_eq hk hh]
  unfold espesorOptimo
  generalize Real.sqrt (k * (K / Cm) * ΔT) = s at hs hs2 ⊢
  have hCm0 := hCm.ne'
  have hk0 := hk.ne'
  have hh0 := hh.ne'
  have hΔT0 := hΔT.ne'
  have hs0 := hs.ne'
  have hD0 := he.ne'
  -- eliminamos K usando s² = k·K·ΔT / Cm
  have hKs : K = Cm * s ^ 2 / (k * ΔT) := by
    rw [hs2]
    field_simp
    try ring
  subst hKs
  have hopt : (s - k / h) * h + k = s * h := by field_simp; try ring
  rw [hopt]
  have key : Cm * e + Cm * s ^ 2 / (k * ΔT) * ΔT * k * h / (e * h + k)
      - (Cm * (s - k / h) + Cm * s ^ 2 / (k * ΔT) * ΔT * k * h / (s * h))
      = Cm * (e * h + k - s * h) ^ 2 / (h * (e * h + k)) := by
    field_simp
    try ring
  have hpos : 0 ≤ Cm * (e * h + k - s * h) ^ 2 / (h * (e * h + k)) :=
    div_nonneg (mul_nonneg hCm.le (sq_nonneg _)) (mul_pos hh he).le
  linarith

/-- **Caso que la tesis no contempla.** Si `K·ΔT·h² ≤ Cm·k` la fórmula da `e_opt ≤ 0`
y entonces el óptimo sobre `e ≥ 0` es **no aislar** (`e = 0`): el costo es creciente. -/
theorem no_rentable (hCm : 0 < Cm) (hk : 0 < k) (hh : 0 < h)
    (hcond : K * ΔT * h ^ 2 ≤ Cm * k) {e : ℝ} (he : 0 ≤ e) :
    costo Cm K ΔT k h 0 ≤ costo Cm K ΔT k h e := by
  rw [costo_eq hk hh, costo_eq hk hh]
  have hD : 0 < e * h + k := by nlinarith
  have hk0 := hk.ne'
  have hD0 := hD.ne'
  have key : Cm * e + K * ΔT * k * h / (e * h + k) - (Cm * 0 + K * ΔT * k * h / (0 * h + k))
      = e * (Cm * (e * h + k) - K * ΔT * h ^ 2) / (e * h + k) := by
    field_simp
    try ring
  have hpos : 0 ≤ e * (Cm * (e * h + k) - K * ΔT * h ^ 2) / (e * h + k) :=
    div_nonneg (mul_nonneg he (by nlinarith [mul_nonneg hCm.le (mul_nonneg he hh.le)])) hD.le
  linarith

/-- `e_opt > 0` exactamente cuando `K·ΔT·h² > Cm·k`; si no, vale `no_rentable`. -/
theorem espesorOptimo_pos_iff (hCm : 0 < Cm) (hk : 0 < k) (hh : 0 < h) :
    0 < espesorOptimo Cm K ΔT k h ↔ Cm * k < K * ΔT * h ^ 2 := by
  have hCm0 := hCm.ne'
  have hh0 := hh.ne'
  have e1 : k * (K / Cm) * ΔT - (k / h) ^ 2 = k * (K * ΔT * h ^ 2 - Cm * k) / (Cm * h ^ 2) := by
    field_simp
    try ring
  unfold espesorOptimo
  rw [sub_pos, Real.lt_sqrt (div_pos hk hh).le, ← sub_pos, e1,
    div_pos_iff_of_pos_right (mul_pos hCm (pow_pos hh 2)), mul_pos_iff_of_pos_left hk, sub_pos]

end OptimoEconomico.Plana

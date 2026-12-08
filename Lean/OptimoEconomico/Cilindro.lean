/-
# Espesor óptimo-económico: cilindro (tubería)

`r` = radio exterior del tubo, `ρ = e + r` = radio exterior del aislante, `L` = longitud.

* Volumen:      `V(e) = π L ((e+r)² − r²)`                         ⇒ `V'(e) = 2 π L (e + r)`
* Resistencia:  `R(e) = ln((e+r)/r)/k + 1/(h (e+r))`  (por `2πL`)
* Calor:        `Q(e) = 2 π L ΔT / R(e)`
* Costo:        `Ct(e) = Cm V(e) + K Q(e)`

Ecuación de la tesis (pág. 62):
`(e+r)·(h(e+r)·ln((e+r)/r) + k)² / (h k (h(e+r) − k)) = (K / Cm)·ΔT`.
-/
import Mathlib

open Real

namespace OptimoEconomico.Cilindro

noncomputable def resistencia (k h r e : ℝ) : ℝ :=
  Real.log ((e + r) / r) / k + 1 / (h * (e + r))

noncomputable def calor (L ΔT k h r e : ℝ) : ℝ :=
  2 * π * L * ΔT / resistencia k h r e

noncomputable def costo (Cm K L ΔT k h r e : ℝ) : ℝ :=
  Cm * (π * L * ((e + r) ^ 2 - r ^ 2)) + K * calor L ΔT k h r e

/-- `A = h(e+r)·ln((e+r)/r) + k`, el término que aparece al cuadrado. -/
noncomputable def A (k h r e : ℝ) : ℝ := h * (e + r) * Real.log ((e + r) / r) + k

/-- Derivada de `Q` según la tesis (pág. 62). -/
noncomputable def dCalor (L ΔT k h r e : ℝ) : ℝ :=
  2 * π * L * ΔT * (k - h * (e + r)) * h * k / A k h r e ^ 2

noncomputable def dCosto (Cm K L ΔT k h r e : ℝ) : ℝ :=
  Cm * (2 * π * L * (e + r)) + K * dCalor L ΔT k h r e

/-- Lado izquierdo de la ecuación de la tesis (idéntico al usado en `calculator.py`). -/
noncomputable def ladoIzq (k h r e : ℝ) : ℝ :=
  (e + r) * A k h r e ^ 2 / (h * k * (h * (e + r) - k))

variable {Cm K L ΔT k h r : ℝ}

theorem log_nonneg_of_nonneg (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) :
    0 ≤ Real.log ((e + r) / r) :=
  Real.log_nonneg ((one_le_div hr).mpr (by linarith))

theorem A_pos (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) :
    0 < A k h r e := by
  unfold A
  have := log_nonneg_of_nonneg hr he
  have : 0 ≤ h * (e + r) * Real.log ((e + r) / r) :=
    mul_nonneg (mul_nonneg hh.le (by linarith)) this
  linarith

theorem resistencia_pos (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) :
    0 < resistencia k h r e := by
  unfold resistencia
  have := div_nonneg (log_nonneg_of_nonneg hr he) hk.le
  have : 0 < 1 / (h * (e + r)) := one_div_pos.mpr (mul_pos hh (by linarith))
  linarith

theorem hasDerivAt_resistencia (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) :
    HasDerivAt (resistencia k h r) ((h * (e + r) - k) / (k * h * (e + r) ^ 2)) e := by
  have hρ : 0 < e + r := by linarith
  have hk0 := hk.ne'
  have hh0 := hh.ne'
  have hr0 := hr.ne'
  have hρ0 := hρ.ne'
  have h1 : HasDerivAt (fun x : ℝ => (x + r) / r) (1 / r) e :=
    ((hasDerivAt_id' e).add_const r).div_const r
  have h2 := (h1.log (div_pos hρ hr).ne').div_const k
  have h3 : HasDerivAt (fun x : ℝ => h * (x + r)) (h * 1) e :=
    ((hasDerivAt_id' e).add_const r).const_mul h
  have h4 := h2.add (h3.inv (mul_pos hh hρ).ne')
  convert h4 using 1 <;> first
    | (funext x; simp only [resistencia, Pi.add_apply, Pi.inv_apply, Pi.mul_apply, Pi.div_apply]; ring)
    | (field_simp; try ring)

/-- **La derivada del calor de la tesis es correcta.** -/
theorem hasDerivAt_calor (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) :
    HasDerivAt (calor L ΔT k h r) (dCalor L ΔT k h r e) e := by
  have hρ : 0 < e + r := by linarith
  have hR := resistencia_pos hk hh hr he
  have hA := A_pos hk hh hr he
  have hk0 := hk.ne'
  have hh0 := hh.ne'
  have hr0 := hr.ne'
  have hρ0 := hρ.ne'
  have hA0 := hA.ne'
  have h1 := ((hasDerivAt_resistencia hk hh hr he).inv hR.ne').const_mul (2 * π * L * ΔT)
  unfold A at hA0
  convert h1 using 1 <;> first
    | (funext x; simp only [calor, Pi.add_apply, Pi.inv_apply, Pi.mul_apply, Pi.div_apply]; ring)
    | (unfold dCalor A; simp only [resistencia]; field_simp; try ring)

theorem hasDerivAt_costo (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) :
    HasDerivAt (costo Cm K L ΔT k h r) (dCosto Cm K L ΔT k h r e) e := by
  have hx : HasDerivAt (fun x : ℝ => x + r) 1 e := (hasDerivAt_id' e).add_const r
  have hV : HasDerivAt (fun x : ℝ => π * L * ((x + r) ^ 2 - r ^ 2)) (π * L * (2 * (e + r))) e := by
    have := ((hx.mul hx).sub_const (r ^ 2)).const_mul (π * L)
    convert this using 1 <;> first | (funext x; simp only [Pi.add_apply, Pi.inv_apply, Pi.mul_apply, Pi.div_apply]; ring) | ring
  have := (hV.const_mul Cm).add ((hasDerivAt_calor (L := L) (ΔT := ΔT) hk hh hr he).const_mul K)
  convert this using 1 <;> first | (funext x; simp only [costo]) | ((try unfold dCosto); (try simp only [Pi.mul_apply]); ring)

/-- Factorización clave: `Ct'(e) = 2πL/A² · (Cm·(e+r)·A² − K·ΔT·h·k·(h(e+r) − k))`. -/
theorem dCosto_eq (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) :
    dCosto Cm K L ΔT k h r e =
      2 * π * L / A k h r e ^ 2 *
        (Cm * (e + r) * A k h r e ^ 2 - K * ΔT * h * k * (h * (e + r) - k)) := by
  have hA0 := (A_pos hk hh hr he).ne'
  unfold dCosto dCalor
  field_simp
  try ring

/-- **Debajo del radio crítico no hay óptimo.** Si `e + r ≤ k/h`, entonces `Ct'(e) > 0`:
agregar aislante siempre encarece. -/
theorem dCosto_pos_bajo_radio_critico (hCm : 0 < Cm) (hK : 0 ≤ K) (hL : 0 < L) (hΔT : 0 ≤ ΔT)
    (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) (hc : h * (e + r) ≤ k) :
    0 < dCosto Cm K L ΔT k h r e := by
  have hA := A_pos hk hh hr he
  rw [dCosto_eq hk hh hr he]
  have h2πL : 0 < 2 * π * L := mul_pos (mul_pos two_pos Real.pi_pos) hL
  apply mul_pos (div_pos h2πL (pow_pos hA 2))
  have h1 : 0 < Cm * (e + r) * A k h r e ^ 2 :=
    mul_pos (mul_pos hCm (by linarith)) (pow_pos hA 2)
  have h2 : K * ΔT * h * k * (h * (e + r) - k) ≤ 0 :=
    mul_nonpos_of_nonneg_of_nonpos
      (mul_nonneg (mul_nonneg (mul_nonneg hK hΔT) hh.le) hk.le) (by linarith)
  linarith

/-- **La ecuación de la tesis caracteriza los puntos estacionarios** (fuera del radio
crítico). Esto valida tanto la tesis como `calculator.py`. -/
theorem estacionario_iff (hCm : 0 < Cm) (hL : 0 < L) (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    {e : ℝ} (he : 0 ≤ e) (hc : k < h * (e + r)) :
    dCosto Cm K L ΔT k h r e = 0 ↔ ladoIzq k h r e = K / Cm * ΔT := by
  have hA := A_pos hk hh hr he
  have h2πL : 0 < 2 * π * L := mul_pos (mul_pos two_pos Real.pi_pos) hL
  have hP : 2 * π * L / A k h r e ^ 2 ≠ 0 := (div_pos h2πL (pow_pos hA 2)).ne'
  have hD : h * k * (h * (e + r) - k) ≠ 0 :=
    (mul_pos (mul_pos hh hk) (by linarith)).ne'
  rw [dCosto_eq hk hh hr he, mul_eq_zero, or_iff_right hP, sub_eq_zero]
  unfold ladoIzq
  rw [div_mul_eq_mul_div, div_eq_div_iff hD hCm.ne']
  constructor <;> intro H <;> linarith

/-
**Lo que NO se cumple para todos los casos** (verificado numéricamente, ver
`Lean/ANALISIS.md`): si `r < k/h` (tubo más delgado que el radio crítico) la ecuación
`ladoIzq = (K/Cm)·ΔT` puede tener DOS soluciones. La primera es un MÁXIMO local de `Ct`
(pasa justo después del radio crítico), la segunda el mínimo local. Además el mínimo
global sobre `e ≥ 0` puede ser `e = 0`. Por eso la ecuación es condición NECESARIA, pero
no suficiente. Ejemplo: k = 0.05, h = 10, r = 0.003, (K/Cm)·ΔT ≈ 2.72 ⇒
raíces e ≈ 0.0020 (máximo, Ct ≈ 169.7) y e ≈ 0.0979 (mínimo, Ct ≈ 81.5).
-/

end OptimoEconomico.Cilindro

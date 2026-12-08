/-
# Espesor óptimo-económico: esfera (tanque)

`r` = radio exterior del tanque, `ρ = e + r`.

* Volumen:      `V(e) = (4/3) π ((e+r)³ − r³)`                ⇒ `V'(e) = 4 π (e + r)²`
  (en la tesis, pág. 62, aparece `4πL(e+r)²`: la `L` sobra, es una errata)
* Resistencia:  `R(e) = e / (4π (e+r) r k) + 1 / (4π (e+r)² h)`
* Calor:        `Q(e) = ΔT / R(e)`
* Costo:        `Ct(e) = Cm V(e) + K Q(e)`

Ecuación de la tesis (pág. 63):
`(e+r)·(e h (e+r) + r k)² / (r² k h (h(e+r) − 2k)) = (K / Cm)·ΔT`   ← CORRECTA

Ecuación implementada en `calculator.py` (`optimo_economico_esfera`):
`(e+r)·(h(e+r)² − h r (e+r) + k r)² / ((e+r)² h k (h(e+r) − 2k)) = (K / Cm)·ΔT`   ← INCORRECTA
(el denominador tiene `(e+r)²` en lugar de `r²`).
-/
import Mathlib

open Real

namespace OptimoEconomico.Esfera

noncomputable def resistencia (k h r e : ℝ) : ℝ :=
  e / (4 * π * (e + r) * r * k) + 1 / (4 * π * (e + r) ^ 2 * h)

noncomputable def calor (ΔT k h r e : ℝ) : ℝ := ΔT / resistencia k h r e

noncomputable def costo (Cm K ΔT k h r e : ℝ) : ℝ :=
  Cm * (4 / 3 * π * ((e + r) ^ 3 - r ^ 3)) + K * calor ΔT k h r e

/-- `B = e h (e+r) + k r`. -/
noncomputable def B (k h r e : ℝ) : ℝ := e * h * (e + r) + k * r

/-- Derivada del calor según la tesis (pág. 62). -/
noncomputable def dCalor (ΔT k h r e : ℝ) : ℝ :=
  -(4 * π * ΔT * h * k * r ^ 2 * (e + r) * (h * (e + r) - 2 * k)) / B k h r e ^ 2

noncomputable def dCosto (Cm K ΔT k h r e : ℝ) : ℝ :=
  Cm * (4 * π * (e + r) ^ 2) + K * dCalor ΔT k h r e

/-- Lado izquierdo de la ecuación de la tesis. -/
noncomputable def ladoIzqTesis (k h r e : ℝ) : ℝ :=
  (e + r) * B k h r e ^ 2 / (r ^ 2 * k * h * (h * (e + r) - 2 * k))

/-- Lado izquierdo tal como está en `calculator.py`. -/
noncomputable def ladoIzqCodigo (k h r e : ℝ) : ℝ :=
  (e + r) * (h * (e + r) ^ 2 - h * r * (e + r) + k * r) ^ 2 /
    ((e + r) ^ 2 * h * k * (h * (e + r) - 2 * k))

variable {Cm K ΔT k h r : ℝ}

theorem B_pos (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) : 0 < B k h r e := by
  unfold B
  have : 0 ≤ e * h * (e + r) := mul_nonneg (mul_nonneg he hh.le) (by linarith)
  have : 0 < k * r := mul_pos hk hr
  linarith

theorem resistencia_eq (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) :
    resistencia k h r e = B k h r e / (4 * π * (e + r) ^ 2 * r * k * h) := by
  have hρ : (e + r) ≠ 0 := by linarith
  have := Real.pi_pos.ne'
  have := hk.ne'
  have := hh.ne'
  have := hr.ne'
  unfold resistencia B
  field_simp
  try ring

theorem resistencia_pos (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) :
    0 < resistencia k h r e := by
  rw [resistencia_eq hk hh hr he]
  apply div_pos (B_pos hk hh hr he)
  have : 0 < e + r := by linarith
  have := Real.pi_pos
  positivity

theorem hasDerivAt_resistencia (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) :
    HasDerivAt (resistencia k h r) ((h * (e + r) - 2 * k) / (4 * π * k * h * (e + r) ^ 3)) e := by
  have hρ : 0 < e + r := by linarith
  have hπ := Real.pi_pos
  have hk0 := hk.ne'
  have hh0 := hh.ne'
  have hr0 := hr.ne'
  have hρ0 := hρ.ne'
  have hπ0 := hπ.ne'
  have hx : HasDerivAt (fun x : ℝ => x + r) 1 e := (hasDerivAt_id' e).add_const r
  have d1 : HasDerivAt (fun x : ℝ => 4 * π * (x + r) * r * k) (4 * π * 1 * r * k) e :=
    ((hx.const_mul (4 * π)).mul_const r).mul_const k
  have d2 : HasDerivAt (fun x : ℝ => 4 * π * ((x + r) * (x + r)) * h)
      (4 * π * (1 * (e + r) + (e + r) * 1) * h) e :=
    ((hx.mul hx).const_mul (4 * π)).mul_const h
  have t1 := (hasDerivAt_id' e).div d1 (by positivity)
  have t2 := (hasDerivAt_const e (1 : ℝ)).div d2 (by positivity)
  convert t1.add t2 using 1 <;> first
    | (funext x; simp only [resistencia, Pi.add_apply, Pi.inv_apply, Pi.mul_apply, Pi.div_apply]; ring)
    | (field_simp; try ring)

/-- **La derivada del calor de la tesis (con `r²`) es correcta.** -/
theorem hasDerivAt_calor (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) :
    HasDerivAt (calor ΔT k h r) (dCalor ΔT k h r e) e := by
  have hρ : 0 < e + r := by linarith
  have hR := resistencia_pos hk hh hr he
  have hB := (B_pos hk hh hr he).ne'
  have := Real.pi_pos.ne'
  have := hk.ne'
  have := hh.ne'
  have := hr.ne'
  have := hρ.ne'
  have h1 := ((hasDerivAt_resistencia hk hh hr he).inv hR.ne').const_mul ΔT
  convert h1 using 1 <;> first
    | (funext x; simp only [calor, Pi.add_apply, Pi.inv_apply, Pi.mul_apply, Pi.div_apply]; ring)
    | (unfold dCalor; rw [resistencia_eq hk hh hr he]; field_simp; try ring)

theorem hasDerivAt_costo (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) :
    HasDerivAt (costo Cm K ΔT k h r) (dCosto Cm K ΔT k h r e) e := by
  have hx : HasDerivAt (fun x : ℝ => x + r) 1 e := (hasDerivAt_id' e).add_const r
  have hV := (((hx.mul hx).mul hx).sub_const (r ^ 3)).const_mul (4 / 3 * π)
  have := (hV.const_mul Cm).add ((hasDerivAt_calor (ΔT := ΔT) hk hh hr he).const_mul K)
  convert this using 1 <;> first
    | (funext x; simp only [costo, Pi.add_apply, Pi.inv_apply, Pi.mul_apply, Pi.div_apply]; ring)
    | ((try unfold dCosto); (try simp only [Pi.mul_apply]); ring)

/-- Factorización: `Ct'(e) = 4π(e+r)/B² · (Cm (e+r) B² − K ΔT h k r² (h(e+r) − 2k))`. -/
theorem dCosto_eq (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) :
    dCosto Cm K ΔT k h r e =
      4 * π * (e + r) / B k h r e ^ 2 *
        (Cm * (e + r) * B k h r e ^ 2 - K * ΔT * h * k * r ^ 2 * (h * (e + r) - 2 * k)) := by
  have hB := (B_pos hk hh hr he).ne'
  unfold dCosto dCalor
  field_simp
  try ring

/-- **Debajo del radio crítico (`e + r ≤ 2k/h`) no hay óptimo:** `Ct'(e) > 0`. -/
theorem dCosto_pos_bajo_radio_critico (hCm : 0 < Cm) (hK : 0 ≤ K) (hΔT : 0 ≤ ΔT)
    (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e) (hc : h * (e + r) ≤ 2 * k) :
    0 < dCosto Cm K ΔT k h r e := by
  have hB := B_pos hk hh hr he
  have hρ : 0 < e + r := by linarith
  rw [dCosto_eq hk hh hr he]
  apply mul_pos (div_pos (mul_pos (mul_pos four_pos Real.pi_pos) hρ) (pow_pos hB 2))
  have h1 : 0 < Cm * (e + r) * B k h r e ^ 2 := mul_pos (mul_pos hCm hρ) (pow_pos hB 2)
  have h2 : K * ΔT * h * k * r ^ 2 * (h * (e + r) - 2 * k) ≤ 0 :=
    mul_nonpos_of_nonneg_of_nonpos
      (mul_nonneg (mul_nonneg (mul_nonneg (mul_nonneg hK hΔT) hh.le) hk.le) (sq_nonneg r))
      (by linarith)
  linarith

/-- **La ecuación de la TESIS caracteriza los puntos estacionarios.** -/
theorem estacionario_iff (hCm : 0 < Cm) (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    {e : ℝ} (he : 0 ≤ e) (hc : 2 * k < h * (e + r)) :
    dCosto Cm K ΔT k h r e = 0 ↔ ladoIzqTesis k h r e = K / Cm * ΔT := by
  have hB := B_pos hk hh hr he
  have hρ : 0 < e + r := by linarith
  have hP : 4 * π * (e + r) / B k h r e ^ 2 ≠ 0 :=
    (div_pos (mul_pos (mul_pos four_pos Real.pi_pos) hρ) (pow_pos hB 2)).ne'
  have hD : r ^ 2 * k * h * (h * (e + r) - 2 * k) ≠ 0 :=
    (mul_pos (mul_pos (mul_pos (pow_pos hr 2) hk) hh) (by linarith)).ne'
  rw [dCosto_eq hk hh hr he, mul_eq_zero, or_iff_right hP, sub_eq_zero]
  unfold ladoIzqTesis
  rw [div_mul_eq_mul_div, div_eq_div_iff hD hCm.ne']
  constructor <;> intro H <;> linarith

/-- **Error en `calculator.py`:** su lado izquierdo es el de la tesis multiplicado por
`(r/(e+r))²`. -/
theorem ladoIzqCodigo_eq (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 ≤ e)
    (hc : 2 * k < h * (e + r)) :
    ladoIzqCodigo k h r e = ladoIzqTesis k h r e * (r / (e + r)) ^ 2 := by
  have hρ : (e + r) ≠ 0 := by linarith
  have := hk.ne'
  have := hh.ne'
  have := hr.ne'
  have hD : h * (e + r) - 2 * k ≠ 0 := by linarith
  unfold ladoIzqCodigo ladoIzqTesis B
  field_simp
  try ring

/-- Por tanto, para todo espesor `e > 0` el código resuelve una ecuación distinta:
su lado izquierdo es estrictamente menor, así que su raíz NO es punto estacionario del costo
(sale un espesor mayor que el óptimo). -/
theorem ladoIzqCodigo_lt (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ} (he : 0 < e)
    (hc : 2 * k < h * (e + r)) :
    ladoIzqCodigo k h r e < ladoIzqTesis k h r e := by
  have hρ : 0 < e + r := by linarith
  have hB := B_pos hk hh hr he.le
  have hT : 0 < ladoIzqTesis k h r e := by
    unfold ladoIzqTesis
    exact div_pos (mul_pos hρ (pow_pos hB 2))
      (mul_pos (mul_pos (mul_pos (pow_pos hr 2) hk) hh) (by linarith))
  have hq : (r / (e + r)) ^ 2 < 1 := by
    have h0 : 0 ≤ r / (e + r) := (div_pos hr hρ).le
    have h1 : r / (e + r) < 1 := (div_lt_one hρ).mpr (by linarith)
    nlinarith
  rw [ladoIzqCodigo_eq hk hh hr he.le hc]
  nlinarith

end OptimoEconomico.Esfera

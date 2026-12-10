/-
# La ecuación diferencial para una geometría ARBITRARIA

Una capa de aislante de espesor `e` sobre un cuerpo cualquiera, con capas paralelas
(superficies "offset"), se describe con una sola función:

* `S e` : área de la superficie exterior del aislante cuando el espesor es `e`.

Entonces
* `V'(e) = S(e)`                                (el volumen crece con el área exterior)
* `R(e)  = Rcond(e) + 1/(h S(e))`,  `Rcond'(e) = 1/(k S(e))`   (conducción 1-D en serie)
* `Q(e)  = ΔT / R(e)`,   `Ct(e) = Cm V(e) + K Q(e)`

Plana: `S = A`.  Cilindro: `S = 2πL(r+e)`.  Esfera: `S = 4π(r+e)²`.

Resultados:
1. `hasDerivAt_costo`: `Ct' = Cm·S − K·ΔT·R'/R²` (para cualquier `V`, `R` derivables).
2. `hasDerivAt_resistencia`: `R' = (h S − k S') / (k h S²)`.
   ⇒ **condición crítica general**: `h·S ≤ k·S'` (es decir `S'/S ≥ h/k`).
3. `dCosto_pos_of_critico`: si `R' ≤ 0` entonces `Ct' > 0` (no hay óptimo ahí).
4. `estacionario_iff`: si `R' > 0`, `Ct' = 0 ⇔ S R² / R' = (K/Cm) ΔT`
   — **la ecuación de la tesis vale para cualquier geometría**, y en forma explícita
   (`ecuacion_explicita`): `k h S³ R² / (h S − k S') = (K/Cm) ΔT`.
5. `ecuacion_de_minimo_local`: todo mínimo local interior cumple la ecuación (Fermat).
6. `existe_minimo_global`: si el costo es continuo y crece para `e` grande, existe un
   espesor que minimiza el costo en `[0, ∞)`; es `e = 0` o una solución de la ecuación.
-/
import Mathlib

namespace OptimoEconomico.General

/-- Costo total para una geometría cualquiera. -/
noncomputable def costo (Cm K ΔT : ℝ) (V R : ℝ → ℝ) (e : ℝ) : ℝ :=
  Cm * V e + K * (ΔT / R e)

variable {Cm K ΔT k h e : ℝ}

/-- **(1)** Derivada del costo para cualquier geometría. -/
theorem hasDerivAt_costo {V R : ℝ → ℝ} {s Rp : ℝ} (hV : HasDerivAt V s e)
    (hR : HasDerivAt R Rp e) (hR0 : R e ≠ 0) :
    HasDerivAt (costo Cm K ΔT V R) (Cm * s - K * ΔT * Rp / R e ^ 2) e := by
  have h := (hV.const_mul Cm).add (((hR.inv hR0).const_mul ΔT).const_mul K)
  convert h using 1 <;> first
    | (funext x; simp only [costo, Pi.add_apply, Pi.inv_apply, Pi.mul_apply, Pi.div_apply]; ring)
    | ring

/-- **(2)** Derivada de la resistencia térmica de una capa de geometría arbitraria. -/
theorem hasDerivAt_resistencia {Rc S : ℝ → ℝ} {Sp : ℝ} (hk : 0 < k) (hh : 0 < h)
    (hRc : HasDerivAt Rc (1 / (k * S e)) e) (hS : HasDerivAt S Sp e) (hS0 : 0 < S e) :
    HasDerivAt (fun x => Rc x + 1 / (h * S x)) ((h * S e - k * Sp) / (k * h * S e ^ 2)) e := by
  have hk0 := hk.ne'
  have hh0 := hh.ne'
  have hS0' := hS0.ne'
  have := hRc.add ((hS.const_mul h).inv (mul_pos hh hS0).ne')
  convert this using 1 <;> first
    | (funext x; simp only [Pi.add_apply, Pi.inv_apply, Pi.mul_apply, Pi.div_apply]; ring)
    | (field_simp; ring)

/-- **(3)** Bajo la condición crítica (`R' ≤ 0`, es decir `h S ≤ k S'`) el costo es
estrictamente creciente: no puede haber óptimo interior. -/
theorem dCosto_pos_of_critico (hCm : 0 < Cm) (hK : 0 ≤ K) (hΔT : 0 ≤ ΔT) {s Rv Rp : ℝ}
    (hs : 0 < s) (hRp : Rp ≤ 0) : 0 < Cm * s - K * ΔT * Rp / Rv ^ 2 := by
  have h1 : K * ΔT * Rp ≤ 0 := mul_nonpos_of_nonneg_of_nonpos (mul_nonneg hK hΔT) hRp
  have h2 : K * ΔT * Rp / Rv ^ 2 ≤ 0 := div_nonpos_of_nonpos_of_nonneg h1 (sq_nonneg _)
  have h3 : 0 < Cm * s := mul_pos hCm hs
  linarith

/-- **(4)** La ecuación de la tesis caracteriza los puntos estacionarios en
cualquier geometría. -/
theorem estacionario_iff (hCm : 0 < Cm) {s Rv Rp : ℝ} (hR : 0 < Rv) (hRp : 0 < Rp) :
    Cm * s - K * ΔT * Rp / Rv ^ 2 = 0 ↔ s * Rv ^ 2 / Rp = K / Cm * ΔT := by
  have hR2 : Rv ^ 2 ≠ 0 := (pow_pos hR 2).ne'
  rw [sub_eq_zero, eq_div_iff hR2, div_mul_eq_mul_div, div_eq_div_iff hRp.ne' hCm.ne']
  constructor <;> intro H <;> linarith

/-- Forma explícita de la ecuación general sustituyendo `R' = (hS − kS')/(khS²)`. -/
theorem ecuacion_explicita (hk : 0 < k) (hh : 0 < h) {s Sp Rv : ℝ} (hs : 0 < s)
    (hc : k * Sp < h * s) :
    s * Rv ^ 2 / ((h * s - k * Sp) / (k * h * s ^ 2)) =
      k * h * s ^ 3 * Rv ^ 2 / (h * s - k * Sp) := by
  have := hk.ne'
  have := hh.ne'
  have := hs.ne'
  have hD : h * s - k * Sp ≠ 0 := by linarith
  field_simp

/-- **(5)** Condición necesaria (Fermat): todo mínimo local del costo satisface `R' > 0`
(está más allá del radio crítico) y la ecuación de la tesis. -/
theorem ecuacion_de_minimo_local (hCm : 0 < Cm) (hK : 0 ≤ K) (hΔT : 0 ≤ ΔT)
    {V R : ℝ → ℝ} {s Rp : ℝ} (hV : HasDerivAt V s e) (hR : HasDerivAt R Rp e)
    (hRpos : 0 < R e) (hs : 0 < s) (hmin : IsLocalMin (costo Cm K ΔT V R) e) :
    0 < Rp ∧ s * R e ^ 2 / Rp = K / Cm * ΔT := by
  have hd := hasDerivAt_costo (Cm := Cm) (K := K) (ΔT := ΔT) hV hR hRpos.ne'
  have h0 := hmin.hasDerivAt_eq_zero hd
  have hRp : 0 < Rp := by
    by_contra hneg
    push_neg at hneg
    have := dCosto_pos_of_critico (Rv := R e) hCm hK hΔT hs hneg
    linarith
  exact ⟨hRp, (estacionario_iff hCm hRpos hRp).mp h0⟩

/-- **(6)** Existencia de un espesor óptimo en `[0, ∞)` para cualquier costo continuo que
a partir de cierto espesor `B` ya no baja de `Ct(0)` (lo que ocurre siempre, porque `V → ∞`
y `Q` está acotada). -/
theorem existe_minimo_global {f : ℝ → ℝ} (hf : ContinuousOn f (Set.Ici 0)) {B : ℝ}
    (hB0 : 0 ≤ B) (hB : ∀ x, B ≤ x → f 0 ≤ f x) :
    ∃ x ∈ Set.Ici (0 : ℝ), IsMinOn f (Set.Ici 0) x := by
  obtain ⟨x, hx, hmin⟩ := (isCompact_Icc (a := (0 : ℝ)) (b := B)).exists_isMinOn
    ⟨0, le_refl 0, hB0⟩ (hf.mono Set.Icc_subset_Ici_self)
  refine ⟨x, hx.1, isMinOn_iff.mpr fun y hy => ?_⟩
  by_cases hyB : y ≤ B
  · exact isMinOn_iff.mp hmin y ⟨hy, hyB⟩
  · exact (isMinOn_iff.mp hmin 0 ⟨le_refl 0, hB0⟩).trans (hB y (le_of_not_ge hyB))

end OptimoEconomico.General

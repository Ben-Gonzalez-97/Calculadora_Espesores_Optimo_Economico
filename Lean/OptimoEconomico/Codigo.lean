/-
# Lo que hace `calculator.py`, y el efecto de la eficiencia `η`

* La ecuación de pared plana del código, `(e + k/h)² = k·(K/Cm)·ΔT`, es la de la tesis.
* La eficiencia: la tesis (pág. 56) y el código (antes de corregirlo) usan `K = C2·ha·añ·η·10⁻³`. Si la planta
  tiene eficiencia `η`, para reponer un calor `Q` hay que comprar `Q/η` de combustible, así
  que lo correcto es `K = C2·ha·añ·10⁻³/η`. El `K` del código es `η²` veces el correcto
  y, como la raíz crece con `K`, **el código subestima el espesor óptimo** en las tres
  geometrías.
-/
import OptimoEconomico.Plana
import OptimoEconomico.Unicidad

open Set

namespace OptimoEconomico.Codigo

/-- La ecuación de pared plana de `calculator.py` equivale a la de la tesis. -/
theorem plana_codigo_iff {Cm K ΔT k h e : ℝ} (hCm : 0 < Cm) (hk : 0 < k) (hh : 0 < h)
    (hΔT : 0 < ΔT) :
    (e + k / h) ^ 2 = k * (K / Cm) * ΔT ↔ (e * h + k) ^ 2 / (k * h ^ 2 * ΔT) = K / Cm := by
  have hZ : k * h ^ 2 * ΔT ≠ 0 := (mul_pos (mul_pos hk (pow_pos hh 2)) hΔT).ne'
  have e1 : e + k / h = (e * h + k) / h := by field_simp
  rw [e1, div_pow, div_eq_iff (pow_ne_zero 2 hh.ne'), div_eq_iff hZ]
  constructor <;> intro H <;> rw [H] <;> ring

/-- Factor económico tal como está en la tesis y en el código. -/
noncomputable def Kcodigo (C2 ha an η : ℝ) : ℝ := C2 * ha * an * η / 1000

/-- Factor económico con la eficiencia bien modelada: costo del combustible `C2/η`. -/
noncomputable def Kreal (C2 ha an η : ℝ) : ℝ := C2 * ha * an / η / 1000

theorem Kcodigo_eq {C2 ha an η : ℝ} (hη : η ≠ 0) :
    Kcodigo C2 ha an η = η ^ 2 * Kreal C2 ha an η := by
  unfold Kcodigo Kreal
  field_simp

theorem Kcodigo_lt_Kreal {C2 ha an η : ℝ} (hc : 0 < C2 * ha * an) (hη0 : 0 < η) (hη1 : η < 1) :
    Kcodigo C2 ha an η < Kreal C2 ha an η := by
  rw [Kcodigo_eq hη0.ne']
  have hK : 0 < Kreal C2 ha an η := by unfold Kreal; positivity
  have : η ^ 2 < 1 := by nlinarith
  nlinarith

/-- Pared plana: con `η < 1` el espesor del código es menor que el correcto. -/
theorem plana_subestima {Cm ΔT k h C2 ha an η : ℝ} (hCm : 0 < Cm) (hk : 0 < k) (hΔT : 0 < ΔT)
    (hc : 0 < C2 * ha * an) (hη0 : 0 < η) (hη1 : η < 1) :
    Plana.espesorOptimo Cm (Kcodigo C2 ha an η) ΔT k h <
      Plana.espesorOptimo Cm (Kreal C2 ha an η) ΔT k h := by
  have hlt := Kcodigo_lt_Kreal hc hη0 hη1
  have h0 : 0 ≤ k * (Kcodigo C2 ha an η / Cm) * ΔT := by unfold Kcodigo; positivity
  unfold Plana.espesorOptimo
  have : k * (Kcodigo C2 ha an η / Cm) * ΔT < k * (Kreal C2 ha an η / Cm) * ΔT := by
    gcongr
  linarith [Real.sqrt_lt_sqrt h0 this]

/-- Cilindro (sobre el umbral): la raíz crece estrictamente con `(K/Cm)·ΔT`. -/
theorem cil_raiz_creciente {k h r e₁ e₂ T₁ T₂ : ℝ} (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : (1 + Real.sqrt 3) / 2 ≤ h * r / k) (he₁ : 0 ≤ e₁) (he₂ : 0 ≤ e₂)
    (h₁ : Cilindro.ladoIzq k h r e₁ = T₁) (h₂ : Cilindro.ladoIzq k h r e₂ = T₂) (hT : T₁ < T₂) :
    e₁ < e₂ := by
  by_contra hle
  push Not at hle
  have := (Unicidad.cil_ladoIzq_strictMonoOn hk hh hr hb).monotoneOn he₂ he₁ hle
  linarith

/-- Esfera (sobre el umbral): la raíz crece estrictamente con `(K/Cm)·ΔT`. -/
theorem esf_raiz_creciente {k h r e₁ e₂ T₁ T₂ : ℝ} (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : 1 + Real.sqrt 2 ≤ h * r / k) (he₁ : 0 ≤ e₁) (he₂ : 0 ≤ e₂)
    (h₁ : Esfera.ladoIzqTesis k h r e₁ = T₁) (h₂ : Esfera.ladoIzqTesis k h r e₂ = T₂)
    (hT : T₁ < T₂) : e₁ < e₂ := by
  by_contra hle
  push Not at hle
  have := (Unicidad.esf_ladoIzq_strictMonoOn hk hh hr hb).monotoneOn he₂ he₁ hle
  linarith

/-- Con `η < 1`, `(Kcodigo/Cm)·ΔT < (Kreal/Cm)·ΔT`: combinado con `cil_raiz_creciente` y
`esf_raiz_creciente`, el código da un espesor menor que el óptimo correcto. -/
theorem objetivo_codigo_lt {Cm ΔT C2 ha an η : ℝ} (hCm : 0 < Cm) (hΔT : 0 < ΔT)
    (hc : 0 < C2 * ha * an) (hη0 : 0 < η) (hη1 : η < 1) :
    Kcodigo C2 ha an η / Cm * ΔT < Kreal C2 ha an η / Cm * ΔT := by
  have := Kcodigo_lt_Kreal hc hη0 hη1
  gcongr

end OptimoEconomico.Codigo

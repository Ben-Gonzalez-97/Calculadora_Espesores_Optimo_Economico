/-
# Unicidad del óptimo para una geometría ARBITRARIA

Una capa de aislante se describe con su área exterior `S(e)` (y sus derivadas `S'`, `S''`)
y con su resistencia de conducción `Rc(e)`, con `Rc' = 1/(k S)` (conducción 1-D por
superficies paralelas). Definimos

* `R  = Rc + 1/(h S)`                         resistencia total
* `D  = h S − k S'`                           (`D > 0` ⇔ estamos más allá del espesor crítico)
* `Φ  = S R² / R' = k h S³ R² / D`            lado izquierdo de la ecuación de la tesis
* `G  = 2 h S S' + k S S'' − 3 k S'²`         término geométrico

Resultado clave (`hasDerivAt_phi`):

    Φ' = S·R·(2 D² + k h S R G) / D²

Por tanto:

1. **Criterio exacto** (`phi_strictMonoOn`): si `2D² + k h S R G > 0` para todo `e > 0`,
   `Φ` es estrictamente creciente y el óptimo es único (`optimo_unico`, `no_aislar`,
   `existe_raiz`).
2. **Criterio solo geométrico** (`phi_strictMonoOn_of_G`): basta `G ≥ 0`, es decir,
   `3 k S'² ≤ 2 h S S' + k S S''`. No depende de `R` ni de los datos económicos.
   Para `S ∝ ρⁿ` da `h ρ / k ≥ (2n+1)/2` (1,5 en el cilindro, 2,5 en la esfera): un poco más
   conservador que el umbral exacto (1,366 y 2,414).
3. **Condición necesaria en el borde** (`deriv_phi_neg_of_borde`): si `Rc(0) = 0` y
   `2 D(0)² + k G(0) < 0`, entonces `Φ'(0) < 0`: `Φ` empieza decreciendo y hay datos
   económicos con dos raíces (la menor es un máximo del costo).
   Para `S ∝ ρⁿ`, `2D² + kG ≥ 0` en `e = 0` es exactamente `2b² − 2nb − n ≥ 0`.
-/
import OptimoEconomico.General
import OptimoEconomico.Unicidad
import OptimoEconomico.Cilindro
import OptimoEconomico.Esfera

open Set

namespace OptimoEconomico.General

/-- Una capa de aislante de geometría arbitraria. Todas las hipótesis físicas quedan
agrupadas aquí, para no olvidar ninguna en los enunciados. -/
structure Capa where
  /-- conductividad del aislante -/
  k : ℝ
  /-- coeficiente de convección exterior -/
  h : ℝ
  /-- área exterior del aislante en función del espesor -/
  S : ℝ → ℝ
  S' : ℝ → ℝ
  S'' : ℝ → ℝ
  /-- volumen de aislante -/
  V : ℝ → ℝ
  /-- resistencia de conducción del aislante -/
  Rc : ℝ → ℝ
  k_pos : 0 < k
  h_pos : 0 < h
  S_pos : ∀ e, 0 ≤ e → 0 < S e
  Rc_nonneg : ∀ e, 0 ≤ e → 0 ≤ Rc e
  hasDerivAt_S : ∀ e, 0 ≤ e → HasDerivAt S (S' e) e
  hasDerivAt_S' : ∀ e, 0 ≤ e → HasDerivAt S' (S'' e) e
  hasDerivAt_V : ∀ e, 0 ≤ e → HasDerivAt V (S e) e
  hasDerivAt_Rc : ∀ e, 0 ≤ e → HasDerivAt Rc (1 / (k * S e)) e

namespace Capa

variable (c : Capa)

/-- Resistencia total `R = Rc + 1/(h S)`. -/
noncomputable def R (e : ℝ) : ℝ := c.Rc e + 1 / (c.h * c.S e)

/-- `D = h S − k S'`. -/
noncomputable def D (e : ℝ) : ℝ := c.h * c.S e - c.k * c.S' e

/-- `Φ = S R²/R' = k h S³ R² / D`. -/
noncomputable def phi (e : ℝ) : ℝ := c.k * c.h * c.S e ^ 3 * c.R e ^ 2 / c.D e

/-- Término geométrico `G = 2 h S S' + k S S'' − 3 k S'²`. -/
noncomputable def G (e : ℝ) : ℝ :=
  2 * c.h * c.S e * c.S' e + c.k * c.S e * c.S'' e - 3 * c.k * c.S' e ^ 2

/-- Costo total `Cm·V + K·ΔT/R`. -/
noncomputable def costo (Cm K ΔT : ℝ) (e : ℝ) : ℝ := General.costo Cm K ΔT c.V c.R e

variable {c}

theorem R_pos {e : ℝ} (he : 0 ≤ e) : 0 < c.R e := by
  unfold R
  have := c.Rc_nonneg e he
  have := one_div_pos.mpr (mul_pos c.h_pos (c.S_pos e he))
  linarith

theorem hasDerivAt_R {e : ℝ} (he : 0 ≤ e) :
    HasDerivAt c.R (c.D e / (c.k * c.h * c.S e ^ 2)) e := by
  have := General.hasDerivAt_resistencia (Rc := c.Rc) c.k_pos c.h_pos
    (c.hasDerivAt_Rc e he) (c.hasDerivAt_S e he) (c.S_pos e he)
  exact this

theorem hasDerivAt_D {e : ℝ} (he : 0 ≤ e) :
    HasDerivAt c.D (c.h * c.S' e - c.k * c.S'' e) e :=
  ((c.hasDerivAt_S e he).const_mul c.h).sub ((c.hasDerivAt_S' e he).const_mul c.k)

/-- **Derivada de `Φ` para cualquier geometría:** `Φ' = S R (2D² + k h S R G) / D²`. -/
theorem hasDerivAt_phi {e : ℝ} (he : 0 ≤ e) (hD : 0 < c.D e) :
    HasDerivAt c.phi
      (c.S e * c.R e * (2 * c.D e ^ 2 + c.k * c.h * c.S e * c.R e * c.G e) / c.D e ^ 2) e := by
  have hk := c.k_pos.ne'
  have hh := c.h_pos.ne'
  have hS := (c.S_pos e he).ne'
  have hD0 := hD.ne'
  have hN := (((c.hasDerivAt_S e he).pow 3).const_mul (c.k * c.h)).mul ((hasDerivAt_R (c := c) he).pow 2)
  have := hN.div (hasDerivAt_D (c := c) he) hD0
  convert this using 1
  unfold G
  simp only [Pi.mul_apply, Pi.pow_apply]
  field_simp
  unfold D
  ring

/-- **Criterio exacto:** si `2D² + k h S R G > 0` para todo `e > 0` (y `D > 0` en `e ≥ 0`),
`Φ` es estrictamente creciente en `[0, ∞)`. -/
theorem phi_strictMonoOn (hD : ∀ e, 0 ≤ e → 0 < c.D e)
    (hcrit : ∀ e, 0 < e → 0 < 2 * c.D e ^ 2 + c.k * c.h * c.S e * c.R e * c.G e) :
    StrictMonoOn c.phi (Ici 0) := by
  apply strictMonoOn_of_deriv_pos (convex_Ici 0)
  · intro e he
    exact (hasDerivAt_phi (c := c) he (hD e he)).continuousAt.continuousWithinAt
  · intro e he
    rw [interior_Ici] at he
    have he' : (0:ℝ) < e := he
    rw [(hasDerivAt_phi (c := c) he'.le (hD e he'.le)).deriv]
    exact div_pos (mul_pos (mul_pos (c.S_pos e he'.le) (R_pos (c := c) he'.le)) (hcrit e he'))
      (pow_pos (hD e he'.le) 2)

/-- **Criterio solo geométrico:** basta `G ≥ 0`, es decir `3kS'² ≤ 2hSS' + kSS''`. -/
theorem phi_strictMonoOn_of_G (hD : ∀ e, 0 ≤ e → 0 < c.D e) (hG : ∀ e, 0 ≤ e → 0 ≤ c.G e) :
    StrictMonoOn c.phi (Ici 0) := by
  apply phi_strictMonoOn hD
  intro e he
  have h1 : 0 < 2 * c.D e ^ 2 := by have := hD e he.le; positivity
  have h2 : 0 ≤ c.k * c.h * c.S e * c.R e * c.G e :=
    mul_nonneg (mul_nonneg (mul_nonneg (mul_nonneg c.k_pos.le c.h_pos.le)
      (c.S_pos e he.le).le) (R_pos (c := c) he.le).le) (hG e he.le)
  linarith

/-- **Condición necesaria en el borde.** Si el aislante empieza en `e = 0` (`Rc 0 = 0`) y
`2 D(0)² + k G(0) < 0`, entonces `Φ'(0) < 0`: `Φ` empieza decreciendo y la ecuación puede
tener dos raíces. -/
theorem deriv_phi_neg_of_borde (hD : 0 < c.D 0) (hRc : c.Rc 0 = 0)
    (hb : 2 * c.D 0 ^ 2 + c.k * c.G 0 < 0) : deriv c.phi 0 < 0 := by
  rw [(hasDerivAt_phi (c := c) le_rfl hD).deriv]
  have hS := c.S_pos 0 le_rfl
  have hR : c.R 0 = 1 / (c.h * c.S 0) := by unfold R; rw [hRc, zero_add]
  have hkey : c.k * c.h * c.S 0 * c.R 0 * c.G 0 = c.k * c.G 0 := by
    rw [hR]; field_simp [c.h_pos.ne', hS.ne']
  rw [hkey]
  exact div_neg_of_neg_of_pos (mul_neg_of_pos_of_neg (mul_pos hS (R_pos (c := c) le_rfl)) hb)
    (pow_pos hD 2)

/-! ### Del signo de `Φ − T` al óptimo del costo -/

variable {Cm K ΔT : ℝ}

/-- `Ct'(e) = (Cm R'/R²)·(Φ(e) − (K/Cm)·ΔT)`. -/
theorem dCosto_eq (hCm : 0 < Cm) {e : ℝ} (he : 0 ≤ e) (hD : 0 < c.D e) :
    Cm * c.S e - K * ΔT * (c.D e / (c.k * c.h * c.S e ^ 2)) / c.R e ^ 2 =
      Cm * (c.D e / (c.k * c.h * c.S e ^ 2)) / c.R e ^ 2 * (c.phi e - K / Cm * ΔT) := by
  have := c.k_pos.ne'
  have := c.h_pos.ne'
  have := (c.S_pos e he).ne'
  have := (R_pos (c := c) he).ne'
  have := hD.ne'
  have := hCm.ne'
  unfold phi
  field_simp

theorem factor_pos (hCm : 0 < Cm) {e : ℝ} (he : 0 ≤ e) (hD : 0 < c.D e) :
    0 < Cm * (c.D e / (c.k * c.h * c.S e ^ 2)) / c.R e ^ 2 := by
  have := c.S_pos e he
  have := R_pos (c := c) he
  have := c.k_pos
  have := c.h_pos
  positivity

theorem hasDerivAt_costo {e : ℝ} (he : 0 ≤ e) :
    HasDerivAt (c.costo Cm K ΔT)
      (Cm * c.S e - K * ΔT * (c.D e / (c.k * c.h * c.S e ^ 2)) / c.R e ^ 2) e :=
  General.hasDerivAt_costo (c.hasDerivAt_V e he) (hasDerivAt_R (c := c) he) (R_pos (c := c) he).ne'

/-- **Teorema de unicidad para cualquier geometría.** Si `Φ` es estrictamente creciente en
`[0, ∞)` (por ejemplo, por `phi_strictMonoOn` o `phi_strictMonoOn_of_G`) y `e₀ ≥ 0` cumple la
ecuación, `e₀` es la única raíz y el mínimo global del costo. -/
theorem optimo_unico (hCm : 0 < Cm) (hD : ∀ e, 0 ≤ e → 0 < c.D e)
    (hmono : StrictMonoOn c.phi (Ici 0)) {e₀ : ℝ} (he₀ : 0 ≤ e₀)
    (hraiz : c.phi e₀ = K / Cm * ΔT) :
    (∀ e, 0 ≤ e → c.phi e = K / Cm * ΔT → e = e₀) ∧
    (∀ e, 0 ≤ e → c.costo Cm K ΔT e₀ ≤ c.costo Cm K ΔT e) := by
  refine ⟨fun e he hE => hmono.injOn he he₀ (hE.trans hraiz.symm), ?_⟩
  apply Unicidad.minimo_de_signo he₀ (fun e he => hasDerivAt_costo (c := c) he)
  · intro e he hlt
    rw [dCosto_eq (c := c) hCm he (hD e he)]
    have := hmono he he₀ hlt
    exact mul_nonpos_of_nonneg_of_nonpos (factor_pos (c := c) hCm he (hD e he)).le (by linarith)
  · intro e hlt
    have he : 0 ≤ e := by linarith
    rw [dCosto_eq (c := c) hCm he (hD e he)]
    have := hmono he₀ he hlt
    exact mul_nonneg (factor_pos (c := c) hCm he (hD e he)).le (by linarith)

/-- **Cuándo no conviene aislar (cualquier geometría).** -/
theorem no_aislar (hCm : 0 < Cm) (hD : ∀ e, 0 ≤ e → 0 < c.D e)
    (hmono : StrictMonoOn c.phi (Ici 0)) (hT : K / Cm * ΔT ≤ c.phi 0) :
    ∀ e, 0 ≤ e → c.costo Cm K ΔT 0 ≤ c.costo Cm K ΔT e := by
  apply Unicidad.minimo_de_signo le_rfl (fun e he => hasDerivAt_costo (c := c) he)
  · intro e he hlt; linarith
  · intro e hlt
    have he : 0 ≤ e := by linarith
    rw [dCosto_eq (c := c) hCm he (hD e he)]
    have := hmono (le_refl (0:ℝ)) he hlt
    exact mul_nonneg (factor_pos (c := c) hCm he (hD e he)).le (by linarith)

/-- **Existencia (cualquier geometría).** Si `Φ(0) < T ≤ Φ(E)` para algún `E ≥ 0`, hay una
raíz `e₀ > 0`. (En plano, cilindro y esfera, `Φ → ∞`, así que siempre existe tal `E`.) -/
theorem existe_raiz (hD : ∀ e, 0 ≤ e → 0 < c.D e) {T E : ℝ} (hE : 0 ≤ E)
    (hT0 : c.phi 0 < T) (hTE : T ≤ c.phi E) : ∃ e₀, 0 < e₀ ∧ c.phi e₀ = T := by
  have hcont : ContinuousOn c.phi (Icc 0 E) := fun e he =>
    (hasDerivAt_phi (c := c) he.1 (hD e he.1)).continuousAt.continuousWithinAt
  obtain ⟨e₀, ⟨h0, -⟩, hfe⟩ := intermediate_value_Icc hE hcont ⟨hT0.le, hTE⟩
  refine ⟨e₀, lt_of_le_of_ne h0 ?_, hfe⟩
  rintro rfl
  exact absurd hfe hT0.ne

end Capa

/-! ### Instancias: las tres geometrías de la tesis son `Capa`s (las hipótesis no son vacías) -/

open Real in
/-- Pared plana, por unidad de área: `S = 1`, `Rc = e/k`, `V = e`. -/
noncomputable def plana {k h : ℝ} (hk : 0 < k) (hh : 0 < h) : Capa where
  k := k
  h := h
  S := fun _ => 1
  S' := fun _ => 0
  S'' := fun _ => 0
  V := fun e => e
  Rc := fun e => e / k
  k_pos := hk
  h_pos := hh
  S_pos := fun _ _ => one_pos
  Rc_nonneg := fun _ he => div_nonneg he hk.le
  hasDerivAt_S := fun e _ => hasDerivAt_const e 1
  hasDerivAt_S' := fun e _ => hasDerivAt_const e 0
  hasDerivAt_V := fun e _ => hasDerivAt_id' e
  hasDerivAt_Rc := fun e _ => by simpa using (hasDerivAt_id' e).div_const k

open Real in
/-- Cilindro, por unidad de longitud: `S = 2π(r+e)`, `Rc = ln((r+e)/r)/(2πk)`. -/
noncomputable def cilindro {k h r : ℝ} (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) : Capa where
  k := k
  h := h
  S := fun e => 2 * π * (e + r)
  S' := fun _ => 2 * π
  S'' := fun _ => 0
  V := fun e => π * ((e + r) ^ 2 - r ^ 2)
  Rc := fun e => Real.log ((e + r) / r) / (2 * π * k)
  k_pos := hk
  h_pos := hh
  S_pos := fun e he => by have := Real.pi_pos; positivity
  Rc_nonneg := fun e he => div_nonneg
    (Real.log_nonneg ((one_le_div hr).mpr (by linarith))) (by have := Real.pi_pos; positivity)
  hasDerivAt_S := fun e _ => by
    simpa using (((hasDerivAt_id' e).add_const r).const_mul (2 * π))
  hasDerivAt_S' := fun e _ => hasDerivAt_const e (2 * π)
  hasDerivAt_V := fun e _ => by
    have hx : HasDerivAt (fun x : ℝ => x + r) 1 e := (hasDerivAt_id' e).add_const r
    convert ((hx.pow 2).sub_const (r ^ 2)).const_mul π using 1; ring
  hasDerivAt_Rc := fun e he => by
    have hρ : 0 < e + r := by linarith
    have h1 := ((((hasDerivAt_id' e).add_const r).div_const r).log
      (div_pos hρ hr).ne').div_const (2 * π * k)
    convert h1 using 1
    have := Real.pi_pos.ne'
    field_simp

open Real in
/-- Esfera: `S = 4π(r+e)²`, `Rc = e/(4π(r+e) r k)`. -/
noncomputable def esfera {k h r : ℝ} (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) : Capa where
  k := k
  h := h
  S := fun e => 4 * π * (e + r) ^ 2
  S' := fun e => 8 * π * (e + r)
  S'' := fun _ => 8 * π
  V := fun e => 4 / 3 * π * ((e + r) ^ 3 - r ^ 3)
  Rc := fun e => e / (4 * π * (e + r) * r * k)
  k_pos := hk
  h_pos := hh
  S_pos := fun e he => by have := Real.pi_pos; have : 0 < e + r := by linarith
                          positivity
  Rc_nonneg := fun e he => by have := Real.pi_pos; have : 0 < e + r := by linarith
                              positivity
  hasDerivAt_S := fun e _ => by
    have hx : HasDerivAt (fun x : ℝ => x + r) 1 e := (hasDerivAt_id' e).add_const r
    convert (hx.pow 2).const_mul (4 * π) using 1; ring
  hasDerivAt_S' := fun e _ => by
    simpa using (((hasDerivAt_id' e).add_const r).const_mul (8 * π))
  hasDerivAt_V := fun e _ => by
    have hx : HasDerivAt (fun x : ℝ => x + r) 1 e := (hasDerivAt_id' e).add_const r
    convert ((hx.pow 3).sub_const (r ^ 3)).const_mul (4 / 3 * π) using 1; ring
  hasDerivAt_Rc := fun e he => by
    have hρ : 0 < e + r := by linarith
    have hπ := Real.pi_pos
    have d1 : HasDerivAt (fun x : ℝ => 4 * π * (x + r) * r * k) (4 * π * 1 * r * k) e :=
      ((((hasDerivAt_id' e).add_const r).const_mul (4 * π)).mul_const r).mul_const k
    have := (hasDerivAt_id' e).div d1 (by positivity)
    convert this using 1
    field_simp
    ring

/-- **Pared plana como caso particular:** `G = 0`, así que el criterio geométrico se cumple
siempre y el óptimo es único para cualquier dato. -/
theorem plana_phi_strictMonoOn {k h : ℝ} (hk : 0 < k) (hh : 0 < h) :
    StrictMonoOn (plana hk hh).phi (Ici 0) := by
  apply Capa.phi_strictMonoOn_of_G
  · intro e _; simp [Capa.D, plana]; exact hh
  · intro e _; simp [Capa.G, plana]

/-- **Cilindro, criterio geométrico:** `G ≥ 0` en todo `e ≥ 0` si `2 h r ≥ 3 k`
(`h r/k ≥ 1,5`; el umbral exacto es `1,366`). -/
theorem cilindro_G_nonneg {k h r : ℝ} (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : 3 * k ≤ 2 * h * r) : ∀ e, 0 ≤ e → 0 ≤ (cilindro hk hh hr).G e := by
  intro e he
  simp only [Capa.G, cilindro]
  have := Real.pi_pos
  have : 0 ≤ (2 * h * (e + r) - 3 * k) := by nlinarith
  have e1 : 2 * h * (2 * Real.pi * (e + r)) * (2 * Real.pi) + k * (2 * Real.pi * (e + r)) * 0 -
      3 * k * (2 * Real.pi) ^ 2 = 4 * Real.pi ^ 2 * (2 * h * (e + r) - 3 * k) := by ring
  rw [e1]; positivity

/-- **Esfera, criterio geométrico:** `G ≥ 0` en todo `e ≥ 0` si `2 h r ≥ 5 k`
(`h r/k ≥ 2,5`; el umbral exacto es `2,414`). -/
theorem esfera_G_nonneg {k h r : ℝ} (hk : 0 < k) (hh : 0 < h) (hr : 0 < r)
    (hb : 5 * k ≤ 2 * h * r) : ∀ e, 0 ≤ e → 0 ≤ (esfera hk hh hr).G e := by
  intro e he
  simp only [Capa.G, esfera]
  have := Real.pi_pos
  have hρ : 0 < e + r := by linarith
  have : 0 ≤ (2 * h * (e + r) - 5 * k) := by nlinarith
  have e1 : 2 * h * (4 * Real.pi * (e + r) ^ 2) * (8 * Real.pi * (e + r)) +
      k * (4 * Real.pi * (e + r) ^ 2) * (8 * Real.pi) - 3 * k * (8 * Real.pi * (e + r)) ^ 2 =
      32 * Real.pi ^ 2 * (e + r) ^ 2 * (2 * h * (e + r) - 5 * k) := by ring
  rw [e1]; positivity

/-! ### Comprobación cruzada con las formalizaciones específicas

El `Φ` general, aplicado al cilindro y a la esfera, coincide **exactamente** con el lado
izquierdo de la tesis que se formalizó por separado en `Cilindro.lean` y `Esfera.lean`. -/

theorem cilindro_phi_eq {k h r : ℝ} (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ}
    (he : 0 ≤ e) (hc : k < h * (e + r)) :
    (cilindro hk hh hr).phi e = Cilindro.ladoIzq k h r e := by
  have := Real.pi_pos.ne'
  have := hk.ne'
  have := hh.ne'
  have hρ : e + r ≠ 0 := by linarith
  have hD : h * (e + r) - k ≠ 0 := by linarith
  simp only [Capa.phi, Capa.R, Capa.D, cilindro, Cilindro.ladoIzq, Cilindro.A]
  have hD' : h * (2 * Real.pi * (e + r)) - k * (2 * Real.pi) ≠ 0 := by
    have : h * (2 * Real.pi * (e + r)) - k * (2 * Real.pi) = 2 * Real.pi * (h * (e + r) - k) := by
      ring
    rw [this]; exact mul_ne_zero (mul_ne_zero two_ne_zero Real.pi_pos.ne') hD
  field_simp

theorem esfera_phi_eq {k h r : ℝ} (hk : 0 < k) (hh : 0 < h) (hr : 0 < r) {e : ℝ}
    (he : 0 ≤ e) (hc : 2 * k < h * (e + r)) :
    (esfera hk hh hr).phi e = Esfera.ladoIzqTesis k h r e := by
  have := Real.pi_pos.ne'
  have := hk.ne'
  have := hh.ne'
  have := hr.ne'
  have hρ : e + r ≠ 0 := by linarith
  have hD : h * (e + r) - 2 * k ≠ 0 := by linarith
  simp only [Capa.phi, Capa.R, Capa.D, esfera, Esfera.ladoIzqTesis, Esfera.B]
  rw [show h * (4 * Real.pi * (e + r) ^ 2) - k * (8 * Real.pi * (e + r)) =
      4 * Real.pi * (e + r) * (h * (e + r) - 2 * k) by ring]
  field_simp

end OptimoEconomico.General

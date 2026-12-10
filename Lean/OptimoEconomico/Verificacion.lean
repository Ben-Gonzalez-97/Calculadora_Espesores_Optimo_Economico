/-
# Auditoría de axiomas

`lake build` falla si algún teorema deja de depender SOLO de los tres axiomas estándar de
Lean/Mathlib (`propext`, `Classical.choice`, `Quot.sound`): por ejemplo, si aparece un
`sorry` (`sorryAx`) o se añade un `axiom` nuevo.
Generado por `scripts/gen_verificacion.py`; regenerar al añadir teoremas.
-/
import OptimoEconomico

/-- info: 'OptimoEconomico.Cilindro.log_nonneg_of_nonneg' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Cilindro.log_nonneg_of_nonneg

/-- info: 'OptimoEconomico.Cilindro.A_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Cilindro.A_pos

/-- info: 'OptimoEconomico.Cilindro.resistencia_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Cilindro.resistencia_pos

/-- info: 'OptimoEconomico.Cilindro.hasDerivAt_resistencia' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Cilindro.hasDerivAt_resistencia

/-- info: 'OptimoEconomico.Cilindro.hasDerivAt_calor' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Cilindro.hasDerivAt_calor

/-- info: 'OptimoEconomico.Cilindro.hasDerivAt_costo' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Cilindro.hasDerivAt_costo

/-- info: 'OptimoEconomico.Cilindro.dCosto_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Cilindro.dCosto_eq

/-- info: 'OptimoEconomico.Cilindro.dCosto_pos_bajo_radio_critico' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Cilindro.dCosto_pos_bajo_radio_critico

/-- info: 'OptimoEconomico.Cilindro.estacionario_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Cilindro.estacionario_iff

/-- info: 'OptimoEconomico.Codigo.plana_codigo_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Codigo.plana_codigo_iff

/-- info: 'OptimoEconomico.Codigo.Kcodigo_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Codigo.Kcodigo_eq

/-- info: 'OptimoEconomico.Codigo.Kcodigo_lt_Kreal' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Codigo.Kcodigo_lt_Kreal

/-- info: 'OptimoEconomico.Codigo.plana_subestima' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Codigo.plana_subestima

/-- info: 'OptimoEconomico.Codigo.cil_raiz_creciente' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Codigo.cil_raiz_creciente

/-- info: 'OptimoEconomico.Codigo.esf_raiz_creciente' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Codigo.esf_raiz_creciente

/-- info: 'OptimoEconomico.Codigo.objetivo_codigo_lt' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Codigo.objetivo_codigo_lt

/-- info: 'OptimoEconomico.Esfera.B_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Esfera.B_pos

/-- info: 'OptimoEconomico.Esfera.resistencia_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Esfera.resistencia_eq

/-- info: 'OptimoEconomico.Esfera.resistencia_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Esfera.resistencia_pos

/-- info: 'OptimoEconomico.Esfera.hasDerivAt_resistencia' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Esfera.hasDerivAt_resistencia

/-- info: 'OptimoEconomico.Esfera.hasDerivAt_calor' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Esfera.hasDerivAt_calor

/-- info: 'OptimoEconomico.Esfera.hasDerivAt_costo' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Esfera.hasDerivAt_costo

/-- info: 'OptimoEconomico.Esfera.dCosto_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Esfera.dCosto_eq

/-- info: 'OptimoEconomico.Esfera.dCosto_pos_bajo_radio_critico' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Esfera.dCosto_pos_bajo_radio_critico

/-- info: 'OptimoEconomico.Esfera.estacionario_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Esfera.estacionario_iff

/-- info: 'OptimoEconomico.Esfera.ladoIzqCodigo_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Esfera.ladoIzqCodigo_eq

/-- info: 'OptimoEconomico.Esfera.ladoIzqCodigo_lt' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Esfera.ladoIzqCodigo_lt

/-- info: 'OptimoEconomico.General.hasDerivAt_costo' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.hasDerivAt_costo

/-- info: 'OptimoEconomico.General.hasDerivAt_resistencia' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.hasDerivAt_resistencia

/-- info: 'OptimoEconomico.General.dCosto_pos_of_critico' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.dCosto_pos_of_critico

/-- info: 'OptimoEconomico.General.estacionario_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.estacionario_iff

/-- info: 'OptimoEconomico.General.ecuacion_explicita' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.ecuacion_explicita

/-- info: 'OptimoEconomico.General.ecuacion_de_minimo_local' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.ecuacion_de_minimo_local

/-- info: 'OptimoEconomico.General.existe_minimo_global' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.existe_minimo_global

/-- info: 'OptimoEconomico.General.Capa.R_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.Capa.R_pos

/-- info: 'OptimoEconomico.General.Capa.hasDerivAt_R' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.Capa.hasDerivAt_R

/-- info: 'OptimoEconomico.General.Capa.hasDerivAt_D' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.Capa.hasDerivAt_D

/-- info: 'OptimoEconomico.General.Capa.hasDerivAt_phi' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.Capa.hasDerivAt_phi

/-- info: 'OptimoEconomico.General.Capa.phi_strictMonoOn' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.Capa.phi_strictMonoOn

/-- info: 'OptimoEconomico.General.Capa.phi_strictMonoOn_of_G' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.Capa.phi_strictMonoOn_of_G

/-- info: 'OptimoEconomico.General.Capa.deriv_phi_neg_of_borde' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.Capa.deriv_phi_neg_of_borde

/-- info: 'OptimoEconomico.General.Capa.dCosto_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.Capa.dCosto_eq

/-- info: 'OptimoEconomico.General.Capa.factor_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.Capa.factor_pos

/-- info: 'OptimoEconomico.General.Capa.hasDerivAt_costo' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.Capa.hasDerivAt_costo

/-- info: 'OptimoEconomico.General.Capa.optimo_unico' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.Capa.optimo_unico

/-- info: 'OptimoEconomico.General.Capa.no_aislar' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.Capa.no_aislar

/-- info: 'OptimoEconomico.General.Capa.existe_raiz' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.Capa.existe_raiz

/-- info: 'OptimoEconomico.General.plana_phi_strictMonoOn' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.plana_phi_strictMonoOn

/-- info: 'OptimoEconomico.General.cilindro_G_nonneg' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.cilindro_G_nonneg

/-- info: 'OptimoEconomico.General.esfera_G_nonneg' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.esfera_G_nonneg

/-- info: 'OptimoEconomico.General.cilindro_phi_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.cilindro_phi_eq

/-- info: 'OptimoEconomico.General.esfera_phi_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.General.esfera_phi_eq

/-- info: 'OptimoEconomico.Plana.costo_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Plana.costo_eq

/-- info: 'OptimoEconomico.Plana.hasDerivAt_costo' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Plana.hasDerivAt_costo

/-- info: 'OptimoEconomico.Plana.estacionario_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Plana.estacionario_iff

/-- info: 'OptimoEconomico.Plana.ecuacion_iff_espesorOptimo' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Plana.ecuacion_iff_espesorOptimo

/-- info: 'OptimoEconomico.Plana.minimo_global' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Plana.minimo_global

/-- info: 'OptimoEconomico.Plana.no_rentable' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Plana.no_rentable

/-- info: 'OptimoEconomico.Plana.espesorOptimo_pos_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Plana.espesorOptimo_pos_iff

/-- info: 'OptimoEconomico.Unicidad.psiCil_deriv' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.psiCil_deriv

/-- info: 'OptimoEconomico.Unicidad.psiEsf_deriv' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.psiEsf_deriv

/-- info: 'OptimoEconomico.Unicidad.psiCil_umbral' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.psiCil_umbral

/-- info: 'OptimoEconomico.Unicidad.psiEsf_umbral' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.psiEsf_umbral

/-- info: 'OptimoEconomico.Unicidad.psiCil_hasDerivAt' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.psiCil_hasDerivAt

/-- info: 'OptimoEconomico.Unicidad.gCil_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.gCil_pos

/-- info: 'OptimoEconomico.Unicidad.psiCil_strictMonoOn' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.psiCil_strictMonoOn

/-- info: 'OptimoEconomico.Unicidad.psiEsf_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.psiEsf_eq

/-- info: 'OptimoEconomico.Unicidad.phiEsf_hasDerivAt' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.phiEsf_hasDerivAt

/-- info: 'OptimoEconomico.Unicidad.phiEsf_strictMonoOn' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.phiEsf_strictMonoOn

/-- info: 'OptimoEconomico.Unicidad.minimo_de_signo' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.minimo_de_signo

/-- info: 'OptimoEconomico.Unicidad.cil_ladoIzq_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.cil_ladoIzq_eq

/-- info: 'OptimoEconomico.Unicidad.cil_sobre_critico' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.cil_sobre_critico

/-- info: 'OptimoEconomico.Unicidad.cil_ladoIzq_strictMonoOn' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.cil_ladoIzq_strictMonoOn

/-- info: 'OptimoEconomico.Unicidad.cil_dCosto_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.cil_dCosto_eq

/-- info: 'OptimoEconomico.Unicidad.cil_factor_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.cil_factor_pos

/-- info: 'OptimoEconomico.Unicidad.cil_optimo_unico' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.cil_optimo_unico

/-- info: 'OptimoEconomico.Unicidad.cil_no_aislar' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.cil_no_aislar

/-- info: 'OptimoEconomico.Unicidad.psiCil_cota' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.psiCil_cota

/-- info: 'OptimoEconomico.Unicidad.cil_continuousOn' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.cil_continuousOn

/-- info: 'OptimoEconomico.Unicidad.cil_existe_raiz' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.cil_existe_raiz

/-- info: 'OptimoEconomico.Unicidad.esf_ladoIzq_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.esf_ladoIzq_eq

/-- info: 'OptimoEconomico.Unicidad.esf_sobre_critico' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.esf_sobre_critico

/-- info: 'OptimoEconomico.Unicidad.esf_ladoIzq_strictMonoOn' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.esf_ladoIzq_strictMonoOn

/-- info: 'OptimoEconomico.Unicidad.esf_dCosto_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.esf_dCosto_eq

/-- info: 'OptimoEconomico.Unicidad.esf_factor_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.esf_factor_pos

/-- info: 'OptimoEconomico.Unicidad.esf_optimo_unico' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.esf_optimo_unico

/-- info: 'OptimoEconomico.Unicidad.esf_no_aislar' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.esf_no_aislar

/-- info: 'OptimoEconomico.Unicidad.phiEsf_cota' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.phiEsf_cota

/-- info: 'OptimoEconomico.Unicidad.esf_continuousOn' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.esf_continuousOn

/-- info: 'OptimoEconomico.Unicidad.esf_existe_raiz' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms OptimoEconomico.Unicidad.esf_existe_raiz

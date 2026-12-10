# Verificación formal del modelo de espesor óptimo-económico

Este documento analiza la ecuación diferencial de la tesis (Fase II: Diseño, págs. 55-63)
y su implementación en `BackAPI/src/services/calculator.py`, junto con su formalización en
Lean 4 + Mathlib (`Lean/OptimoEconomico/*.lean`).

> **Estado de la verificación.** `lake build` compila los 8 archivos sin errores
> (Lean 4.29.0 + Mathlib v4.29.0), sin `sorry`, y los teoremas solo dependen de los
> axiomas estándar (`propext`, `Classical.choice`, `Quot.sound`). `Verificacion.lean` lo
> comprueba en cada compilación para los 90 teoremas: si apareciera un `sorry` o un axioma
> nuevo, `lake build` fallaría. Los contraejemplos
> numéricos se verificaron con SciPy, y las identidades también con SymPy.

## 1. El modelo

Con `K = C2·ha·añ·η·10⁻³`:

    Ct(e) = Ci + Cm·V(e) + K·Q(e)
    Ct'(e) = 0   ⇔   V'(e)/Q'(e) = −K/Cm          (ecuación diferencial de la tesis)

| Geometría | `V'(e)` | `Q'(e)` | Ecuación final |
|---|---|---|---|
| Plana | `A` | `−ΔT·A·k·h²/(eh+k)²` | `(eh+k)²/(k h² ΔT) = K/Cm` |
| Cilindro | `2πL(e+r)` | `2πLΔT(k−h(e+r))hk / A²`, `A = h(e+r)ln((e+r)/r)+k` | `(e+r)A²/(hk(h(e+r)−k)) = (K/Cm)ΔT` |
| Esfera | `4π(e+r)²` | `−4πΔT·hk r²(e+r)(h(e+r)−2k) / B²`, `B = eh(e+r)+kr` | `(e+r)B²/(r²kh(h(e+r)−2k)) = (K/Cm)ΔT` |

## 2. Lo que está correcto ✅

| Afirmación | Teorema Lean |
|---|---|
| Las tres derivadas `Q'(e)` de la tesis son correctas | `Plana.hasDerivAt_costo`, `Cilindro.hasDerivAt_calor`, `Esfera.hasDerivAt_calor` |
| `Ct'(e)=0` ⇔ ecuación final, en las 3 geometrías (fuera del radio crítico) | `*.estacionario_iff` |
| Plana: el despeje con raíz positiva es legítimo y da solución única | `Plana.ecuacion_iff_espesorOptimo` |
| Plana: el punto estacionario es un **mínimo global** (la tesis no lo demuestra; se prueba con `Ct(e)−Ct(e*) = Cm(eh+k−sh)²/(h(eh+k)) ≥ 0`) | `Plana.minimo_global` |
| Bajo el radio crítico (`r_c = k/h` en el cilindro, `2k/h` en la esfera) `Ct' > 0`: ahí no hay óptimo | `*.dCosto_pos_bajo_radio_critico` |
| La ecuación del cilindro en `calculator.py` coincide con la tesis | `Cilindro.ladoIzq` (misma expresión) |

## 3. Errores en la tesis (erratas) ✏️

1. **Pág. 61, solución de la pared plana.** La tesis escribe `e = √(k h² C2 ha añ η ΔT·10⁻³ / Cm) − k/h`,
   pero falta dividir la raíz entre `h`. Lo correcto es
   `e = √(k·C2·ha·añ·η·ΔT·10⁻³ / Cm) − k/h`. Además, las unidades no cuadran en la versión impresa.
   El código sí usa la forma correcta.
2. **Pág. 62, esfera.** Se escribe `V' = 4πL(e+r)²`, y en una esfera no hay `L`. En el paso de
   sustitución aparece `(Ln(e/r+1)h(e+r)+k)²`, copiado del cilindro. La derivada se rotula
   `Q̈(cilindro)`. La ecuación final de la esfera, en cambio, **sí es correcta**.
3. **Notación.** `Q̈` (dos puntos) indica una segunda derivada, pero se usa para la primera.
   Lo adecuado es `Q̇` o `dQ/de`.
4. **Págs. 55-56.** Se escribe `Cfn = Energía perdida + Costo real` y
   `Costo real = Costo teórico + Eficiencia`, pero en las fórmulas son productos.
5. **Modelado de la eficiencia (conceptual).** La tesis argumenta que, como la máquina no es
   100 % eficiente, la pérdida cuesta *más*. Eso implica `costo real = C2/η`, pero el modelo
   multiplica por `η`, lo que **reduce** el costo y da un espesor óptimo menor. Con η = 0.85,
   el término `K` queda subestimado por un factor de 0.85² ≈ 0.72. Conviene revisarlo o
   justificarlo explícitamente.

## 4. "¿Se cumple para todos los casos?": no del todo ⚠️

La ecuación `Ct'(e) = 0` es condición **necesaria** de óptimo interior, **no suficiente**:

* **Plana:** si `K·ΔT·h² ≤ Cm·k`, la fórmula da `e ≤ 0` y el óptimo real es **no aislar**
  (`e = 0`). Teoremas `Plana.no_rentable` y `Plana.espesorOptimo_pos_iff`.
* **Cilindro y esfera con `r < r_c`** (tubos delgados): la ecuación tiene **dos raíces**. La primera
  es un **máximo** local del costo. Ejemplo con k = 0.05, h = 10, r = 0.003 y (K/Cm)ΔT = 2.72:

  | raíz | `Ct` |
  |---|---|
  | `e = 0` (sin aislar) | 153.8 |
  | `e ≈ 0.0020` ← máximo | 169.7 |
  | `e ≈ 0.0979` ← mínimo | 81.5 |

  Con (K/Cm)ΔT pequeño, el mínimo global puede ser `e = 0`.
* El enunciado correcto, ya demostrado para la pared plana, es:
  **el óptimo es `max(0, e*)`**, donde `e*` es la raíz *mayor* de la ecuación.

## 5. Errores en `calculator.py` 🐞

> **Corregidos en esta PR: #1 (esfera), #6 y #7 (eficiencia).** Ahora la API coincide con
> `argmin Ct` (calculado numéricamente) en las tres geometrías. Los demás quedan pendientes.

| # | Problema | Efecto | Prueba |
|---|---|---|---|
| 1 ✅ | **Esfera:** el denominador tiene `(e+r)**2` donde debe ir `r**2` | Para todo `e>0` resuelve otra ecuación. r = 0.05 da e = 0.364 cuando lo correcto es 0.110; r = 0.5 da 0.364 cuando lo correcto es 0.243 | `Esfera.ladoIzqCodigo_eq`, `Esfera.ladoIzqCodigo_lt` |
| 2 | **Plana sin rentabilidad:** `sp.solve` devuelve dos raíces negativas y el código toma la primera | Devuelve `e = −0.345` (además de la rama equivocada) cuando lo correcto es `e = 0` | `Plana.no_rentable` |
| 3 | **Cilindro:** el intervalo de búsqueda `[0, 10r]` es demasiado pequeño | Error con r = 0.002, 0.004 y 0.01 (por ejemplo, con r = 0.01 la raíz está en 0.127 > 0.1) | numérico |
| 4 | **Cilindro con `r < r_c`:** hay un polo en `e = r_c − r` y dos raíces. `safe_f_num` sustituye `inf` por `1e6` | `brentq` puede converger al polo o al **máximo** | numérico |
| 5 | **Convección exterior vertical turbulenta:** el código pone `(v**4/H)**0.5` y la tesis (ec. 6) pone `⁵√(v⁴/H)` | `h` sale muy grande (no es una ecuación de la tesis, pero está mal transcrita) | tesis pág. 77 |
| 6 ✅ | **Eficiencia, gráfica contra `η`:** el rango por defecto es `10…100` (en %), y el backend lo sustituye sin dividir entre 100 (el cálculo normal sí divide, en `calculationHandler.js`) | `K` sale entre 10 y 100 veces mayor. Ejemplo: en pared plana, con η = 85 da `e = 2,85 m` en vez de `0,28 m` | `api/calculations.py`, `graphHandler.js` |
| 7 ✅ | **Eficiencia, modelo:** `K` multiplica por `η` (ver §3.5) | El espesor queda subestimado (tabla siguiente) | `Codigo.plana_subestima`, `Codigo.cil_raiz_creciente`, `Codigo.esf_raiz_creciente` |

**Efecto numérico** (k = 0,04, h = 10, ΔT = 150, Cm = 500, C2 = 0,10, ha = 7968, añ = 10,
η = 0,85). Espesores en metros:

| Caso | Código antes de esta PR | Tesis (`η·`, ec. correcta) | Correcto (`/η`) | `argmin Ct` numérico (`/η`) |
|---|---|---|---|---|
| Esfera r = 0,25 | 0,281 | 0,167 | 0,188 | 0,188 |
| Esfera r = 0,5 | 0,281 | 0,200 | 0,227 | 0,227 |
| Esfera r = 1,0 | 0,281 | 0,228 | 0,262 | 0,262 |
| Cilindro r = 0,05 | 0,150 | 0,150 | 0,171 | 0,171 |
| Plana | 0,281 | 0,281 | 0,331 | — |

En la esfera, el código devuelve **lo mismo para todo radio**, y es el espesor de pared plana:
con `(e+r)²` en el denominador, su ecuación queda `(e + k/h)² ≈ k·(K/Cm)·ΔT`.
`Codigo.plana_codigo_iff` demuestra además que la ecuación de pared plana del código sí
equivale a la de la tesis.

**Corrección sugerida para el solver:** si `r < r_c`, buscar a partir de `e = r_c − r`. Luego
ampliar el intervalo hasta encontrar un cambio de signo y quedarse con la raíz mayor. Por
último, comparar `Ct(e*)` con `Ct(0)` y devolver el menor.

## 6. ¿Vale la ecuación para CUALQUIER geometría? (`General.lean`)

Toda capa de aislante con superficies paralelas se describe con una sola función, `S(e)`,
que es el área exterior del aislante. Entonces `V'(e) = S(e)` y
`R(e) = ∫₀ᵉ dx/(k S(x)) + 1/(h S(e))`, y se demuestra en Lean, **para S arbitraria**:

| Resultado | Teorema |
|---|---|
| `R'(e) = (h S − k S') / (k h S²)` | `General.hasDerivAt_resistencia` |
| **Condición crítica general:** `h·S ≤ k·S'` (es decir `S'/S ≥ h/k`). Ahí `Ct' > 0` y no puede haber óptimo | `General.dCosto_pos_of_critico` |
| **Tu ecuación vale para toda geometría:** `Ct' = 0 ⇔ S R²/R' = (K/Cm)ΔT ⇔ k h S³ R² / (h S − k S') = (K/Cm)ΔT` | `General.estacionario_iff`, `General.ecuacion_explicita` |
| Todo mínimo local interior cumple la ecuación (Fermat) | `General.ecuacion_de_minimo_local` |
| Siempre existe un espesor óptimo en `[0,∞)`: es `e = 0` o una raíz de la ecuación | `General.existe_minimo_global` |

Plana (`S = A`), cilindro (`S = 2πL(r+e)`) y esfera (`S = 4π(r+e)²`) son casos particulares.
Con `S'/S = n/ρ` se recupera el radio crítico `r_c = n·k/h` (n = 0, 1, 2).

### Criterio de unicidad (nuevo)

Para la familia `S ∝ ρⁿ` (n = 0 plana, 1 cilindro, 2 esfera; n no entero ≈ formas
intermedias), con `b = h·r/k` el número de Biot del cuerpo, la ecuación tiene **una
única raíz, y esa raíz es el mínimo global**, si y solo si

    h·r/k ≥ (n + √(n² + 2n)) / 2

| Geometría | Umbral | En radios críticos |
|---|---|---|
| Plana (n = 0) | 0 | siempre única |
| Cilindro (n = 1) | (1+√3)/2 ≈ 1,366 | `r ≥ 1,366·r_c` |
| Esfera (n = 2) | 1+√2 ≈ 2,414 | `r ≥ 1,207·r_c` |

El umbral se obtiene analíticamente imponiendo `ψ'(b) = 0`, con `ψ = S R²/R'`, lo que da
`2b² − 2nb − n = 0`. Coincide hasta el cuarto decimal con el cálculo numérico para
n = 0,5; 1; 1,5; 2; 3. **Por debajo del umbral (incluso un poco por ENCIMA del radio
crítico) puede haber dos raíces:** la menor es un máximo y la mayor un mínimo local, que
hay que comparar con `e = 0`.

**Formalizado por completo en `Unicidad.lean`** (necesidad y suficiencia):

| Resultado | Cilindro | Esfera |
|---|---|---|
| Necesidad: `ψ'(b) ≥ 0 ⇔ b ≥ umbral` (por debajo, `ψ` empieza decreciendo) | `psiCil_umbral` | `psiEsf_umbral` |
| Suficiencia: sobre el umbral, `ψ` es estrictamente creciente en `[b, ∞)` | `psiCil_strictMonoOn` | `phiEsf_strictMonoOn` |
| El lado izquierdo de la tesis es estrictamente creciente en `e ≥ 0` | `cil_ladoIzq_strictMonoOn` | `esf_ladoIzq_strictMonoOn` |
| Si `e₀ ≥ 0` cumple la ecuación, es la **única** raíz y el **mínimo global** de `Ct` | `cil_optimo_unico` | `esf_optimo_unico` |
| Si `(K/Cm)ΔT > ladoIzq(0)`, **existe** una raíz `e₀ > 0` (valor intermedio) | `cil_existe_raiz` | `esf_existe_raiz` |
| Si `(K/Cm)ΔT ≤ ladoIzq(0)`, el óptimo es **no aislar** (`e = 0`) | `cil_no_aislar` | `esf_no_aislar` |

Idea de la prueba: `ψ'` se factoriza como `A·g(x)/(x−1)²` en el cilindro, con
`g = 2x(x−1)(ln(x/b)+1) − (x ln(x/b)+1)`, y como `2P·H(x)/(x−2)²` en la esfera, con
`P = x² − bx + b` y `H = 2x³ − (b+5)x² + 3bx − b = b(b²−2b−1) + (x−b)·q(x)`. Sobre el umbral,
`g > 0` y `H > 0` para todo `x > b` (en el cilindro se usa `ln y ≤ y − 1`). Después,
`Ct'(e) = (factor > 0)·(ladoIzq(e) − (K/Cm)ΔT)`, de modo que `Ct'` es negativa antes de la
raíz y positiva después.

**En resumen**, para `h·r/k` por encima del umbral, el espesor óptimo-económico es
**único**: es la raíz de la ecuación de la tesis si `(K/Cm)ΔT > ladoIzq(0)`, y `e = 0` en
caso contrario. Numéricamente, el umbral es exacto: con `r = 0,9·umbral·k/h` el lado
izquierdo deja de ser monótono, y con `r = umbral·k/h` ya lo es.

### Unicidad para CUALQUIER geometría (`GeneralUnicidad.lean`)

La estructura `Capa` agrupa todo lo que define una capa de aislante: `k`, `h`, el área
exterior `S(e)` con sus derivadas `S'` y `S''`, el volumen `V` (con `V' = S`) y la resistencia de conducción
`Rc` (con `Rc' = 1/(kS)`). Con `R = Rc + 1/(hS)`, `D = hS − kS'` y
`Φ = S R²/R' = k h S³ R²/D`, se demuestra:

    Φ' = S·R·(2D² + k h S R G) / D²,     G = 2 h S S' + k S S'' − 3 k S'²

| Resultado | Teorema |
|---|---|
| Derivada de `Φ` para cualquier `S` | `Capa.hasDerivAt_phi` |
| **Criterio exacto:** si `2D² + k h S R G > 0` en todo `e > 0`, `Φ` es estrictamente creciente | `Capa.phi_strictMonoOn` |
| **Criterio solo geométrico:** basta `3kS'² ≤ 2hSS' + kSS''` (`G ≥ 0`), que no depende de los datos económicos | `Capa.phi_strictMonoOn_of_G` |
| **Condición necesaria en el borde:** si `2D(0)² + kG(0) < 0`, `Φ` empieza decreciendo | `Capa.deriv_phi_neg_of_borde` |
| Si `Φ` es creciente: raíz única = mínimo global; si no hay raíz, no aislar; existencia por valor intermedio | `Capa.optimo_unico`, `Capa.no_aislar`, `Capa.existe_raiz` |
| Plano, cilindro y esfera son `Capa`s (las hipótesis no son vacías) | `plana`, `cilindro`, `esfera` |
| Pared plana: `G = 0`, así que el óptimo es único siempre | `plana_phi_strictMonoOn` |
| Criterio geométrico: cilindro `h r/k ≥ 1,5`, esfera `h r/k ≥ 2,5` | `cilindro_G_nonneg`, `esfera_G_nonneg` |
| **Comprobación cruzada:** el `Φ` general coincide exactamente con el lado izquierdo de la tesis en el cilindro y la esfera | `cilindro_phi_eq`, `esfera_phi_eq` |

En `e = 0` vale `R = 1/(hS)`, y la condición exacta queda `2D² + kG ≥ 0`. Para `S ∝ ρⁿ` es
`2b² − 2nb − n ≥ 0`: se recupera el umbral `(n + √(n²+2n))/2`. El criterio `G ≥ 0`, que es
local y algebraico, da `hρ/k ≥ (2n+1)/2`. Es algo más conservador, pero se comprueba solo con
la forma del cuerpo. Por ejemplo, para el desplazamiento paralelo de un cuerpo convexo, la
fórmula de Steiner `S(e) = S₀ + 2Me + 4πe²` hace de `G` un polinomio cúbico en `e`. Esto vale
con la salvedad del supuesto 1 de abajo: la conducción 1-D es solo una aproximación fuera de
plano, cilindro y esfera.

### Supuestos de validez de la ecuación general

1. **Conducción unidimensional.** Es exacta solo para plano, cilindro y esfera, donde por
   simetría las isotermas son superficies paralelas. Para ductos rectangulares, codos o
   bridas `R(e)` no es `∫dx/(kS)` y habría que usar factores de forma. La ecuación
   `V'/Q' = −K/Cm` sigue valiendo, pero con otra `Q(e)`.
2. **`h` constante.** En las correlaciones de la tesis, `h` depende del diámetro exterior,
   que crece con `e`. Cuantificado para la ec. (7) con v = 2 m/s: el error en el espesor
   óptimo es ≤ 1,1 % (r = 1 cm) y baja a 0,5 % (r = 25 cm). **El supuesto es razonable.**
3. **Sin valor temporal del dinero.** `K` multiplica años de forma lineal. Con una tasa de
   descuento, `añ` debe reemplazarse por el factor de valor presente `(1−(1+i)^−n)/i`, y la
   ecuación no cambia de forma.

## 7. Antecedentes en la literatura

Revisión hecha en diciembre de 2026 en Google Scholar, OpenAlex, arXiv, DergiPark, Hrčak y la revista
*Minería y Geología*. Se leyó el texto completo de las fuentes marcadas con [L]. No encontrar
un resultado no prueba que no exista.

| Tema | Estado | Evidencia |
|---|---|---|
| Unicidad del óptimo y umbral en `h·r/k` | **No encontrado** | Aziz (1997) y Kulkarni (1999) estudian el radio crítico solo térmicamente, sin costos. Johns & Lior (1979) [L] suponen que toda tubería está por encima del radio crítico, o sea, esquivan el caso. Ihueze (2007) [L] llama «óptimo» a un espesor térmico, sin modelo de costos, y no estudia la unicidad |
| Eficiencia: `η` divide | **Publicado** | Kaynaklı (2013) [L]: `E = 86400·HDD·U/η`. Fertelli (2013) [L], a partir de Bolattürk (2006): «dividing the annual heat loss by the efficiency of the heating system». Kürekci & Özcan (2020) [L]: `m = q/(H_u·η)`. No se encontró ningún trabajo que multiplique por `η` |
| Fuente citada por la tesis | — | Gilbert-Hernández et al. (2016) [L] no incluye `η` y usa el método discreto de Isover (espesores comerciales), sin derivadas ni radio crítico. El `·η` lo introdujo la tesis |
| Verificación formal | **Prácticamente sin precedentes** | Deniz et al. (2022) formalizan en HOL Light la ecuación del calor 1-D en una placa. No se encontró nada sobre resistencia térmica, radio crítico, espesor de aislamiento ni optimización termoeconómica en Lean, Coq/Rocq, Isabelle o HOL |
| Geometría arbitraria `S(e)` | **Parcial** | Aziz (1997) y Chou (2003) tratan secciones no circulares con análisis 2-D y factores de forma. No se encontró la forma `R = ∫dx/(kS) + 1/(hS)` con el criterio `hS ≤ kS'`, ni el criterio de unicidad `G ≥ 0` |

**Nota sobre Ihueze (2007).** Además de no modelar costos, afirma un espesor crítico
`t_ic = k_i/h_o` para la **pared plana** (ec. 24). En una pared plana el área no crece con
el espesor y las pérdidas bajan siempre (`S' = 0`, así que `D = hS > 0` para todo `e`), de
modo que no existe espesor crítico. Su ec. (36) da además un espesor negativo, `t_i = −k_i/(h_1+h_o)`.

**Posibles aportes de este trabajo:** (1) el criterio de unicidad necesario y suficiente, con
mínimo global y existencia; (2) la ecuación y los criterios crítico y de unicidad para
cualquier geometría; (3) la verificación formal completa en Lean; (4) la corrección del
tratamiento de `η`, respaldada por la literatura. Antes de afirmar prioridad conviene leer el
texto completo de Kaynaklı (2014), de Keçebaş et al. (2011, ATE 31:3929) y de las normas
ISO 12241 y VDI 2055.

**Referencias**

1. Aziz, A. (1997). The critical thickness of insulation. *Heat Transfer Eng.* 18(2):61–91. doi:10.1080/01457639708939897
2. Kulkarni, M. (1999). Critical radius for radial heat conduction: a necessary criterion but not always sufficient. ASME IMECE, 369–382. doi:10.1115/imece1999-1140 (la versión en *Appl. Therm. Eng.* fue retractada: doi:10.1016/j.applthermaleng.2017.12.072)
3. Johns, G. F. & Lior, N. (1979). Optimal insulation of solar heating system pipes and tanks. *Energy* 4:593–621.
4. Ihueze, C. C. (2007). Optimum insulation models for one dimensional steady state heating. *J. Eng. Appl. Sci.* 3:76–86.
5. Kaynaklı, Ö. (2014). Economic thermal insulation thickness for pipes and ducts: a review. *Renew. Sustain. Energy Rev.* 30:184–194. doi:10.1016/j.rser.2013.09.026
6. Kaynaklı, Ö. (2013). Optimum thermal insulation thicknesses and payback periods for building walls in Turkey. *Isı Bilimi ve Tekniği Dergisi* 33(2):45–55.
7. Fertelli, A. (2013). Determination of optimum insulation thickness for different building walls in Turkey. *Trans. FAMENA* 37(2):103–113.
8. Bolattürk, A. (2006). Determination of optimum insulation thickness for building walls with respect to various fuels and climate zones in Turkey. *Appl. Therm. Eng.* 26:1301–1309. doi:10.1016/j.applthermaleng.2005.10.019
9. Kürekci, N. A. & Özcan, M. (2020). A practical method for determination of economic insulation thickness of steel, plastic and copper hot water pipes. *J. Therm. Eng.* 6(1):72–86.
10. Gilbert-Hernández, A., Retirado-Mediaceja, Y., Laurencio-Alfonso, H., Palacios-Rodríguez, A. & Góngora-Leyva, E. (2016). Procedimiento para la selección del espesor óptimo económico de aislamiento térmico en tuberías con trazas de vapor. *Minería y Geología* 32(2):124–139.
11. Chou, H.-M. (2003). Optimum interior area thermal resistance model to analyze the heat transfer characteristics of an insulated pipe with arbitrary shape. *Energy Convers. Manag.* 44(18):2915–2939. doi:10.1016/s0196-8904(03)00069-4
12. Deniz, E., Rashid, A., Hasan, O. & Tahar, S. (2022). On the formalization of the heat conduction problem in HOL. CICM 2022. arXiv:2208.06642

## 8. Cómo compilar

```bash
curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh
cd Lean
lake exe cache get   # descarga Mathlib precompilado
lake build                        # incluye la auditoría de axiomas (Verificacion.lean)
python3 scripts/gen_verificacion.py   # regenerar la auditoría al añadir teoremas
```

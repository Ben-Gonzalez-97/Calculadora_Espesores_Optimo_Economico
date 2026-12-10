# Verificación formal del modelo de espesor óptimo-económico

Este documento analiza la ecuación diferencial de la tesis (Fase II: Diseño, págs. 55-63)
y su implementación en `BackAPI/src/services/calculator.py`, junto con su formalización en
Lean 4 + Mathlib (`Lean/OptimoEconomico/*.lean`).

> **Estado de la verificación.** `lake build` compila los 6 archivos sin errores
> (Lean 4.29.0 + Mathlib v4.29.0), sin `sorry`, y los teoremas solo dependen de los
> axiomas estándar (`propext`, `Classical.choice`, `Quot.sound`). Los contraejemplos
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

## 7. Cómo compilar

```bash
curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh
cd Lean
lake exe cache get   # descarga Mathlib precompilado
lake build
```

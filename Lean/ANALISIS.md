# Verificación formal del modelo de espesor óptimo-económico

Este documento analiza la ecuación diferencial de la tesis (Fase II: Diseño, págs. 55-63)
y su implementación en `BackAPI/src/services/calculator.py`, junto con su formalización en
Lean 4 + Mathlib (`Lean/OptimoEconomico/*.lean`).

> **Estado de la verificación.** Todas las identidades algebraicas y derivadas que se citan
> aquí están comprobadas simbólicamente con SymPy, y los contraejemplos numéricamente.
> Los archivos Lean **todavía no se han compilado**, porque el entorno donde se escribieron
> no tenía Lean instalado. Las definiciones y los enunciados son fieles a la tesis. Es
> probable que alguna táctica (`field_simp`, `linarith`) necesite un ajuste menor al
> compilar con `lake build`.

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

| # | Problema | Efecto | Prueba |
|---|---|---|---|
| 1 | **Esfera:** el denominador tiene `(e+r)**2` donde debe ir `r**2` | Para todo `e>0` resuelve otra ecuación. r = 0.05 da e = 0.364 cuando lo correcto es 0.110; r = 0.5 da 0.364 cuando lo correcto es 0.243 | `Esfera.ladoIzqCodigo_eq`, `Esfera.ladoIzqCodigo_lt` |
| 2 | **Plana sin rentabilidad:** `sp.solve` devuelve dos raíces negativas y el código toma la primera | Devuelve `e = −0.345` (además de la rama equivocada) cuando lo correcto es `e = 0` | `Plana.no_rentable` |
| 3 | **Cilindro:** el intervalo de búsqueda `[0, 10r]` es demasiado pequeño | Error con r = 0.002, 0.004 y 0.01 (por ejemplo, con r = 0.01 la raíz está en 0.127 > 0.1) | numérico |
| 4 | **Cilindro con `r < r_c`:** hay un polo en `e = r_c − r` y dos raíces. `safe_f_num` sustituye `inf` por `1e6` | `brentq` puede converger al polo o al **máximo** | numérico |
| 5 | **Convección exterior vertical turbulenta:** el código pone `(v**4/H)**0.5` y la tesis (ec. 6) pone `⁵√(v⁴/H)` | `h` sale muy grande (no es una ecuación de la tesis, pero está mal transcrita) | tesis pág. 77 |

**Corrección sugerida para el solver:** si `r < r_c`, buscar a partir de `e = r_c − r`. Luego
ampliar el intervalo hasta encontrar un cambio de signo y quedarse con la raíz mayor. Por
último, comparar `Ct(e*)` con `Ct(0)` y devolver el menor.

## 6. Cómo compilar

```bash
curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh
cd Lean
lake exe cache get   # descarga Mathlib precompilado
lake build
```

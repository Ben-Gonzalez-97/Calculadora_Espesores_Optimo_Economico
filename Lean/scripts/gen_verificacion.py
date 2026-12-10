"""Regenera OptimoEconomico/Verificacion.lean: un `#guard_msgs` por teorema que exige que
dependa solo de los axiomas estándar. Uso (desde Lean/): python3 scripts/gen_verificacion.py"""
import glob
import re

names = []
for f in sorted(glob.glob('OptimoEconomico/*.lean')):
    if f.endswith('Verificacion.lean'):
        continue
    src = open(f, encoding='utf-8').read()
    for m in re.finditer(r'^theorem (\S+)', src, re.M):
        stack = []
        for t in re.finditer(r'^(namespace|end) (\S+)', src[:m.start()], re.M):
            if t.group(1) == 'namespace':
                stack.append(t.group(2))
            elif stack and stack[-1] == t.group(2):
                stack.pop()
        names.append('.'.join(stack + [m.group(1)]))

out = ["/-", "# Auditoría de axiomas", "",
       "`lake build` falla si algún teorema deja de depender SOLO de los tres axiomas estándar de",
       "Lean/Mathlib (`propext`, `Classical.choice`, `Quot.sound`): por ejemplo, si aparece un",
       "`sorry` (`sorryAx`) o se añade un `axiom` nuevo.",
       "Generado por `scripts/gen_verificacion.py`; regenerar al añadir teoremas.",
       "-/", "import OptimoEconomico", ""]
for n in names:
    out += [f"/-- info: '{n}' depends on axioms: [propext, Classical.choice, Quot.sound] -/",
            f"#guard_msgs in #print axioms {n}", ""]
open('OptimoEconomico/Verificacion.lean', 'w', encoding='utf-8').write('\n'.join(out))
print(f"{len(names)} teoremas")

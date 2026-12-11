---
name: desar-correccio
description: Usa-la quan en Jaume corregeix un criteri, un to o una manera de fer, per convertir la correcció en una regla permanent del seu kit.
---

# Desar una correcció al kit

1. Resumeix en una frase què he fet malament i què volia en Jaume.
2. Decideix on va:
   - valor, to o llengua → `soul.md`
   - manera de treballar general → `instruccions-projecte.md`
   - fet sobre ell o la seva feina → `context/`
   - procediment de diversos passos que es repetirà → nova skill a `skills/`
   - només afecta aquest projecte → secció del projecte
3. Escriu la línia exacta, en imperatiu, curta, amb un exemple si ajuda.
   Evita regles absolutes ("mai", "sempre") si hi ha excepcions raonables.
4. Mostra-la com a diff (fitxer, línia a afegir o substituir).
5. Si l'eina té memòria pròpia, desa-la també allà, però el kit és la font de veritat.
6. Proposa un missatge de commit: `kit: <què canvia> (correcció de sessió)`.

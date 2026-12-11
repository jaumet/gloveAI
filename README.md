# gloveAI — kit base de customització d'IA

*Per què "glove"*: el programari lliure s'adapta a qui el fa servir com un guant,
perquè l'evoluciona el comú. El programari propietari evoluciona segons el que decideix
el departament de màrqueting. gloveAI aplica la mateixa idea a les IA: que s'ajustin
a la mà de l'usuari.

Versió 0.2 (esborrany) · Llicències: textos CC BY-SA 4.0, scripts GPL-3.0 (vegeu `LICENSING.md`)

Un conjunt de fitxers en markdown, sense dependre de cap proveïdor, per condicionar
qualsevol assistent d'IA (Claude, ChatGPT, Gemini o un model local) amb els meus
criteris. La idea és la del programari lliure: la configuració és meva, està en git,
és portable i se'n pot fer fork.

## Instal·lació

```bash
curl -fsSL https://raw.githubusercontent.com/jaumet/gloveAI/main/install.sh | bash
```

Detalls, requisits i opcions gratuïtes a [INSTALL.md](INSTALL.md).

## Estructura

| Fitxer | Capa | On va a cada eina |
|---|---|---|
| `soul.md` | Identitat, valors, to. Estable. | Preferències de perfil / Custom instructions / system prompt |
| `instruccions-projecte.md` | Regles de treball fixes. | Instruccions de projecte / CLAUDE.md / AGENTS.md |
| `context/` | Qui soc, què faig, materials de referència. | Fitxers de projecte / Knowledge |
| `skills/` | Procediments empaquetats (format SKILL.md). | Skills de Claude; a la resta, enganxats com a instruccions |
| `adaptadors/` | Com muntar el kit a cada proveïdor. | — |
| `soul-curt.md` | Versió curta per a camps amb límit de caràcters. | ChatGPT gratuït, preferències de Claude |
| `install.sh` | Instal·lador d'una sola ordre. | — |
| `proves/` | Bateria per mesurar si la customització aguanta. | — |

## Ordre de càrrega (de més a menys estable)

1. `soul.md` → perfil (s'aplica a totes les converses)
2. `instruccions-projecte.md` → projecte
3. `context/*.md` → fitxers del projecte (pocs i curats)
4. `skills/*` → es carreguen quan toca
5. Memòria del proveïdor → el que s'aprèn sessió a sessió; **revisar-la i
   bolcar-la aquí** periòdicament, perquè la memòria del proveïdor no és portable.

## Cicle de millora (el que "entrena" de debò)

A cada sessió: quan l'IA s'equivoca de criteri, corregeix-la en concret i demana-li
que apliqui la skill `desar-correccio`. Això converteix la correcció en una línia
d'aquest repositori (regla, context o skill). Commit. En 5–10 sessions el kit
reflecteix els teus criteris reals, no els que creies tenir.

## Límit honest

Aquest kit mou to, mètode, prioritats i valors de treball. No canvia els pesos del
model ni salta les polítiques del proveïdor. Per anar més enllà: model de pesos oberts
+ LoRA amb les teves dades (vegeu `adaptadors/local.md`).

Els punts marcats `[?X]` estan pendents de confirmar (vegeu `PREGUNTES.md`).

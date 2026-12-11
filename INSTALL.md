# Instal·lar gloveAI

## La via ràpida (una ordre)

```bash
curl -fsSL https://raw.githubusercontent.com/jaumet/gloveAI/main/install.sh | bash
```

Baixa el kit a `~/.local/share/gloveai`, genera els fitxers per a cada plataforma a
`dist/` i obre un menú per triar on l'instal·les. Si ja tens el repositori clonat:

```bash
git clone https://github.com/jaumet/gloveAI && cd gloveAI && ./install.sh
```

Sense menú, indicant els destins: `./install.sh universal ollama`
(amb curl: `curl -fsSL …/install.sh | bash -s -- universal ollama`).

> Si el repositori és privat, l'ordre `curl` no funciona: fes servir `git clone`.

## Què pot fer l'instal·lador a cada plataforma

Les plataformes web no tenen cap API per desar-hi preferències, així que allà
l'instal·lador fa la feina pesada i deixa per a tu només l'enganxada: genera el text
amb la mida justa, **el copia al porta-retalls i obre la pàgina de configuració**.
Les eines de terminal i els models locals s'instal·len del tot sols.

| Destí | Què fa | Cal pla de pagament? | Requisits |
|---|---|---|---|
| `universal` | Prompt complet per enganxar com a primer missatge de qualsevol xat | **No, ni compte** | Cap |
| `ollama` | Crea el model local `gloveai` amb el kit com a prompt de sistema | **No. Lliure i gratuït** | [Ollama](https://ollama.com/download); 8 GB de RAM per al model per defecte |
| `gemini-cli` | Escriu `~/.gemini/GEMINI.md` | **No** (compte de Google gratuït) | Node.js 20+, `npm install -g @google/gemini-cli` |
| `claude-web` | Preferències + instruccions de projecte + skills en `.zip` | **No** (pla gratuït) | Compte de Claude |
| `chatgpt` | Dos camps de personalització (≤1.500 caràcters) + projecte | **No** (pla gratuït) | Compte d'OpenAI |
| `gemini-web` | Instruccions per a un Gem o skill | **No** | Compte de Google, major de 18 anys |
| `claude-code` | Escriu `~/.claude/CLAUDE.md` i copia les skills a `~/.claude/skills/` | Sí (Pro o API) | Claude Code |
| `codex` | Escriu `~/.codex/AGENTS.md` | Sí (pla de ChatGPT o API) | Codex CLI |

Requisits de l'instal·lador: `bash`, `git`, `awk`, `zip`. Opcionals: `wl-copy`,
`xclip` o `xsel` per al porta-retalls i `xdg-open` per obrir pàgines. Funciona a
Linux, macOS i Windows amb WSL.

## Quin camí triar si no vols pagar res

1. **El més lliure: `ollama`.** Tot passa al teu ordinador, cap empresa per sobre del
   teu prompt de sistema i sense límits d'ús. És l'únic camí on la teva configuració és
   la capa amb més pes. Canvia el model base amb `GLOVEAI_MODEL=qwen3:8b ./install.sh ollama`.
2. **El més còmode: `claude-web` o `chatgpt` amb el pla gratuït.** Totes dues tenen
   preferències i projectes gratis, i Claude també skills. Tens límits d'ús i les
   capes del proveïdor per sobre.
3. **Sense compte: `universal`.** Enganxa el prompt a l'inici de cada conversa en
   qualsevol xat (per exemple [duck.ai](https://duck.ai)). Funciona a tot arreu, però
   s'ha de repetir a cada conversa.

## Què s'instal·la on, i com desfer-ho

Als fitxers locals (`CLAUDE.md`, `GEMINI.md`, `AGENTS.md`) el kit s'escriu entre
`<!-- gloveAI:start -->` i `<!-- gloveAI:end -->`. El que ja hi tenies no es toca, i
tornar a executar l'instal·lador només actualitza aquest bloc.

```bash
./install.sh --uninstall claude-code   # també: gemini-cli, codex, ollama
```

A les plataformes web, esborra-ho des de la seva configuració.

## Actualitzar

Edita els fitxers del kit (`soul.md`, `instruccions-projecte.md`, `skills/`) i torna a
executar `./install.sh` amb els mateixos destins. Si `soul-curt.md` passa de 1.500
caràcters per bloc, l'instal·lador t'avisa, perquè ChatGPT gratuït no l'acceptaria.

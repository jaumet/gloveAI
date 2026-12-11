#!/usr/bin/env bash
# gloveAI — instal·lador del kit de customització d'IA
# Copyright (C) 2026 Jaume Nualart Vilaplana
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Ús:
#   ./install.sh                 menú interactiu
#   ./install.sh <destí>...      instal·la un o més destins
#   ./install.sh --list          llista els destins
#   ./install.sh --uninstall <destí>
#
# Sense clonar res:
#   curl -fsSL https://raw.githubusercontent.com/jaumet/gloveAI/main/install.sh | bash

set -euo pipefail

REPO_URL="https://github.com/jaumet/gloveAI"
HOME_DIR="${GLOVEAI_HOME:-$HOME/.local/share/gloveai}"
OLLAMA_BASE="${GLOVEAI_MODEL:-gemma3:4b}"
START="<!-- gloveAI:start -->"
END="<!-- gloveAI:end -->"

say()  { printf '\033[1;32m›\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m✗\033[0m %s\n' "$*" >&2; exit 1; }
has()  { command -v "$1" >/dev/null 2>&1; }

# --- 1. Trobar (o baixar) el kit -------------------------------------------
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [[ -n "$script_dir" && -f "$script_dir/soul.md" ]]; then
  KIT="$script_dir"
else
  has git || die "Cal git per baixar el kit (sudo apt install git)."
  if [[ -d "$HOME_DIR/.git" ]]; then
    say "Actualitzant el kit a $HOME_DIR"
    git -C "$HOME_DIR" pull -q --ff-only
  else
    say "Baixant el kit a $HOME_DIR"
    git clone -q --depth 1 "$REPO_URL" "$HOME_DIR"
  fi
  KIT="$HOME_DIR"
fi
DIST="$KIT/dist"

# --- 2. Utilitats ------------------------------------------------------------
section() { # extreu una secció '## Títol' de soul-curt.md
  awk -v t="## $1" '$0==t{f=1;next} /^## /{f=0} f' "$KIT/soul-curt.md" | sed '/^$/N;/^\n$/D'
}

clip() { # copia stdin al porta-retalls, si n'hi ha
  if   has wl-copy;  then wl-copy
  elif has xclip;    then xclip -selection clipboard
  elif has xsel;     then xsel --clipboard --input
  elif has pbcopy;   then pbcopy
  elif has clip.exe; then clip.exe
  else cat >/dev/null; return 1; fi
}

open_url() {
  if   has xdg-open; then xdg-open "$1" >/dev/null 2>&1 &
  elif has open;     then open "$1"
  else say "Obre: $1"; fi
}

tty_ok() { ( : </dev/tty ) 2>/dev/null; }

ask() { # pausa interactiva, també quan s'executa amb curl | bash
  tty_ok || return 0
  printf '\033[1;36m?\033[0m %s ' "$1"; read -r _ </dev/tty || true
}

paste_step() { # $1 títol, $2 fitxer, $3 url
  say "$1"
  if clip <"$2"; then say "  Copiat al porta-retalls ($(wc -c <"$2") caràcters)."
  else say "  Copia el contingut de: $2"; fi
  open_url "$3"
  ask "  Enganxa'l i prem Retorn per continuar…"
}

put_block() { # escriu el bloc gloveAI dins d'un fitxer sense tocar la resta
  local file="$1" content="$2" tmp
  mkdir -p "$(dirname "$file")"; touch "$file"
  tmp="$(mktemp)"
  awk -v s="$START" -v e="$END" '$0==s{skip=1} !skip{print} $0==e{skip=0}' "$file" >"$tmp"
  trim "$tmp"
  { cat "$tmp"; [[ -s "$tmp" ]] && echo; echo "$START"; printf '%s\n' "$content"; echo "$END"; } >"$file"
  rm -f "$tmp"
}

trim() { # treu les línies buides del final d'un fitxer
  awk '{a[NR]=$0} NF{last=NR} END{for(i=1;i<=last;i++) print a[i]}' "$1" >"$1.t" && mv "$1.t" "$1"
}

del_block() {
  local file="$1" tmp; [[ -f "$file" ]] || return 0
  tmp="$(mktemp)"
  awk -v s="$START" -v e="$END" '$0==s{skip=1} !skip{print} $0==e{skip=0}' "$file" >"$tmp"
  trim "$tmp"; mv "$tmp" "$file"
}

full_prompt() { cat "$KIT/soul.md"; echo; cat "$KIT/instruccions-projecte.md"; }

# --- 3. Generar els fitxers per a cada plataforma ----------------------------
build() {
  rm -rf "$DIST"; mkdir -p "$DIST"/{universal,claude/skills,chatgpt,gemini,ollama}

  # Universal: qualsevol xat, sense compte ni pla
  { echo "A partir d'ara, en tota aquesta conversa, segueix aquestes instruccions."
    echo "Confirma-ho en una línia i espera la meva primera petició."; echo
    full_prompt; } >"$DIST/universal/prompt.md"

  # Claude (web, escriptori, mòbil)
  { section "Sobre mi"; echo; section "Com has de respondre"; } >"$DIST/claude/preferencies.md"
  cp "$KIT/instruccions-projecte.md" "$DIST/claude/instruccions-projecte.md"
  for d in "$KIT"/skills/*/; do
    n="$(basename "$d")"
    (cd "$KIT/skills" && zip -qr "$DIST/claude/skills/$n.zip" "$n")
  done

  # ChatGPT (dos camps de 1.500 caràcters al pla gratuït)
  section "Sobre mi" >"$DIST/chatgpt/1-sobre-mi.txt"
  section "Com has de respondre" >"$DIST/chatgpt/2-com-respondre.txt"
  { full_prompt; for f in "$KIT"/skills/*/SKILL.md; do echo; awk 'NR==1&&/^---$/{f=1;next} f&&/^---$/{f=0;next} !f' "$f"; done; } \
    >"$DIST/chatgpt/instruccions-projecte.md"

  # Gemini (Gems / skills)
  { full_prompt; } >"$DIST/gemini/instruccions-gem.md"

  # Ollama
  { echo "FROM $OLLAMA_BASE"; echo 'SYSTEM """'; full_prompt | sed 's/"""/" " "/g'; echo '"""'; } \
    >"$DIST/ollama/Modelfile"

  for f in "$DIST/chatgpt/1-sobre-mi.txt" "$DIST/chatgpt/2-com-respondre.txt"; do
    (( $(wc -m <"$f") <= 1500 )) || warn "$(basename "$f") passa de 1.500 caràcters: escurça soul-curt.md"
  done
  say "Fitxers generats a $DIST"
}

# --- 4. Destins ----------------------------------------------------------------
t_universal() {
  paste_step "Prompt universal: enganxa'l com a primer missatge de qualsevol xat." \
    "$DIST/universal/prompt.md" "https://duck.ai"
}

t_claude_web() {
  paste_step "Claude 1/3: Preferències personals (Configuració › General)." \
    "$DIST/claude/preferencies.md" "https://claude.ai/settings/general"
  paste_step "Claude 2/3: crea un projecte i enganxa-hi les instruccions." \
    "$DIST/claude/instruccions-projecte.md" "https://claude.ai/projects"
  say "Claude 3/3: puja cada .zip de $DIST/claude/skills a Configuració › Capacitats › Skills."
  open_url "https://claude.ai/settings/capabilities"
  ask "  Prem Retorn quan les hagis pujat…"
}

t_chatgpt() {
  paste_step "ChatGPT 1/3: Personalització › Més sobre tu." \
    "$DIST/chatgpt/1-sobre-mi.txt" "https://chatgpt.com/#settings/Personalization"
  paste_step "ChatGPT 2/3: Personalització › Instruccions personalitzades." \
    "$DIST/chatgpt/2-com-respondre.txt" "https://chatgpt.com/#settings/Personalization"
  paste_step "ChatGPT 3/3: crea un projecte i enganxa-hi les instruccions (inclouen les skills)." \
    "$DIST/chatgpt/instruccions-projecte.md" "https://chatgpt.com/"
}

t_gemini_web() {
  paste_step "Gemini: crea un Gem (o skill) nou i enganxa-hi les instruccions." \
    "$DIST/gemini/instruccions-gem.md" "https://gemini.google.com/gems/create"
}

t_claude_code() {
  put_block "$HOME/.claude/CLAUDE.md" "$(full_prompt)"
  for d in "$KIT"/skills/*/; do
    n="$(basename "$d")"; mkdir -p "$HOME/.claude/skills/$n"; cp "$d"SKILL.md "$HOME/.claude/skills/$n/"
  done
  say "Claude Code: ~/.claude/CLAUDE.md i ~/.claude/skills/ actualitzats."
  has claude || warn "No trobo l'ordre 'claude'. Claude Code necessita un pla de pagament o clau d'API."
}

t_gemini_cli() {
  put_block "$HOME/.gemini/GEMINI.md" "$(full_prompt)"
  say "Gemini CLI: ~/.gemini/GEMINI.md actualitzat."
  has gemini || warn "No trobo 'gemini'. S'instal·la amb: npm install -g @google/gemini-cli (gratuït amb compte de Google)."
}

t_codex() {
  put_block "$HOME/.codex/AGENTS.md" "$(full_prompt)"
  say "Codex: ~/.codex/AGENTS.md actualitzat."
  has codex || warn "No trobo 'codex'. Codex necessita un pla de ChatGPT o clau d'API."
}

t_ollama() {
  has ollama || die "Cal Ollama (https://ollama.com/download). És lliure i gratuït."
  ollama list | grep -q "^${OLLAMA_BASE}" || { say "Baixant $OLLAMA_BASE…"; ollama pull "$OLLAMA_BASE"; }
  ollama create gloveai -f "$DIST/ollama/Modelfile" >/dev/null
  say "Ollama: model 'gloveai' creat. Prova'l amb: ollama run gloveai"
}

TARGETS=(universal claude-web chatgpt gemini-web claude-code gemini-cli codex ollama)
DESCS=(
  "Qualsevol xat, sense compte (enganxar com a primer missatge)"
  "Claude web/escriptori: preferències, projecte i skills"
  "ChatGPT: personalització i projecte"
  "Gemini: Gem o skill"
  "Claude Code (terminal) — instal·lació automàtica"
  "Gemini CLI (terminal, gratuït) — instal·lació automàtica"
  "Codex CLI (terminal) — instal·lació automàtica"
  "Ollama (model local, lliure i gratuït) — instal·lació automàtica"
)

run() {
  case "$1" in
    universal) t_universal ;;   claude-web) t_claude_web ;;
    chatgpt)   t_chatgpt ;;     gemini-web) t_gemini_web ;;
    claude-code) t_claude_code ;; gemini-cli) t_gemini_cli ;;
    codex)     t_codex ;;       ollama) t_ollama ;;
    build)     : ;;
    *) die "Destí desconegut: $1 (vegeu --list)" ;;
  esac
}

uninstall() {
  case "$1" in
    claude-code) del_block "$HOME/.claude/CLAUDE.md"
                 for d in "$KIT"/skills/*/; do rm -rf "$HOME/.claude/skills/$(basename "$d")"; done ;;
    gemini-cli)  del_block "$HOME/.gemini/GEMINI.md" ;;
    codex)       del_block "$HOME/.codex/AGENTS.md" ;;
    ollama)      ollama rm gloveai ;;
    *) die "A les plataformes web, esborra-ho des de la seva configuració." ;;
  esac
  say "Desinstal·lat: $1"
}

menu() {
  tty_ok || die "No hi ha terminal interactiu: indica els destins, p. ex. ./install.sh universal"
  echo; echo "gloveAI — on vols instal·lar el kit?"; echo
  for i in "${!TARGETS[@]}"; do printf '  %d) %-12s %s\n' "$((i+1))" "${TARGETS[$i]}" "${DESCS[$i]}"; done
  printf '  a) tots els que es puguin fer automàticament\n\n'
  printf 'Tria (p. ex. "1 5" o "a"): '; read -r choice </dev/tty
  sel=()
  for c in $choice; do
    if [[ $c == a ]]; then
      for t in claude-code gemini-cli codex ollama; do
        case $t in claude-code) has claude;; gemini-cli) has gemini;; *) has "$t";; esac && sel+=("$t")
      done
    elif [[ $c =~ ^[0-9]+$ ]] && (( c>=1 && c<=${#TARGETS[@]} )); then sel+=("${TARGETS[$((c-1))]}")
    fi
  done
  [[ ${#sel[@]} -gt 0 ]] || die "No has triat res."
}

# --- 5. Principal --------------------------------------------------------------
case "${1:-}" in
  --list|-l) for i in "${!TARGETS[@]}"; do printf '%-12s %s\n' "${TARGETS[$i]}" "${DESCS[$i]}"; done; exit 0 ;;
  --help|-h) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  --uninstall) [[ -n "${2:-}" ]] || die "Indica què vols desinstal·lar."; uninstall "$2"; exit 0 ;;
esac

build
if [[ $# -gt 0 ]]; then sel=("$@"); else menu; fi
for t in "${sel[@]}"; do run "$t"; done
say "Fet. Prova-ho amb la bateria de proves/bateria.md."

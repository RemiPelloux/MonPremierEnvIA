# shellcheck shell=bash
# Configuration de Claude Code : skills, Pelloux guidelines, consignes globales, commandes maison.

step_skills() {
  local line repo name failed=0 IFS=$'\n'
  for line in $SKILLS; do
    IFS=$' \t\n' # la liste est déjà découpée ; on rend IFS normal aux commandes appelées
    repo="$(echo "$line" | cut -d'|' -f1)"
    name="$(echo "$line" | cut -d'|' -f2)"
    if [ -f "$CLAUDE_DIR/skills/$name/SKILL.md" ]; then ui_ok "Skill $name déjà là"; continue; fi
    ui_task "Skill $name" npx -y skills add "$repo" --skill "$name" --global --agent claude-code --yes \
      || failed=1
  done
  return "$failed"
}

# Remplace le bloc entre les marqueurs dans ~/.claude/CLAUDE.md (ou l'ajoute).
# Tout ce que la personne a écrit en dehors du bloc est conservé.
write_managed_block() { # fichier cible, fichier source du bloc
  local target="$1" block="$2" tmp
  tmp="$(mktemp)"
  if [ -f "$target" ]; then
    cp "$target" "$target.bak"
    awk -v s="$MARK_START" -v e="$MARK_END" '
      $0 == s { skip = 1; next }
      $0 == e { skip = 0; next }
      !skip { print }' "$target" >"$tmp"
  fi
  { printf '%s\n' "$MARK_START"; cat "$block"; printf '%s\n' "$MARK_END"; } >>"$tmp"
  mv "$tmp" "$target"
}

step_claude_config() {
  if [ "${DRY_RUN:-0}" = 1 ]; then ui_info "[simulation] écriture de $CLAUDE_DIR/CLAUDE.md"; return 0; fi
  mkdir -p "$CLAUDE_DIR"
  cp "$KIT_DIR/config/pelloux-guidelines.md" "$CLAUDE_DIR/pelloux-guidelines.md"
  ui_ok "Pelloux guidelines copiées dans $CLAUDE_DIR"
  write_managed_block "$CLAUDE_DIR/CLAUDE.md" "$KIT_DIR/config/CLAUDE.md"
  ui_ok "Consignes ajoutées à $CLAUDE_DIR/CLAUDE.md (ancienne version : CLAUDE.md.bak)"
}

step_helpers() {
  if [ "${DRY_RUN:-0}" = 1 ]; then ui_info "[simulation] commandes copiées dans $LOCAL_BIN"; return 0; fi
  mkdir -p "$LOCAL_BIN"
  install -m 755 "$KIT_DIR/bin/nouveau-projet" "$LOCAL_BIN/nouveau-projet"
  ln -sf "$KIT_DIR/setup.sh" "$LOCAL_BIN/mon-env-ia"
  ui_ok "Commandes ajoutées : nouveau-projet, mon-env-ia"
}

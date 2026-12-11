# Tes skills

Un skill est une fiche de savoir-faire. Claude la charge tout seul quand la tâche s'y prête. Tu peux
aussi l'appeler par son nom avec `/`.

| Skill | À quoi il sert | Exemple |
|---|---|---|
| `humanizer` | retire les tics d'écriture d'IA d'un texte sans changer ce qu'il dit | « Passe le texte de l'accueil au /humanizer. » |
| `design-taste-frontend` | donne une vraie direction artistique à un site, contre le look « fait par une IA » | « Fais la page d'accueil avec /design-taste-frontend. » |
| `impeccable` | critique et peaufine une interface : hiérarchie, couleurs, textes, accessibilité | « /impeccable critique cette page. » |
| `ui-ux-pro-max` | palettes, polices et règles d'ergonomie | « Propose trois palettes pour une app de réservation. » |
| `frontend-design` | aide à faire des choix visuels personnels | « Rends cette page moins générique. » |
| `web-design-guidelines` | vérifie une interface avant de la déclarer finie : contraste, clavier, mobile | « Relis l'interface avec /web-design-guidelines. » |
| `orca-cli` | permet à Claude d'agir dans Orca : créer des tâches, lancer d'autres agents | « Crée une tâche pour corriger le menu et lance Claude dessus. » |

## Quand les utiliser

- Un texte que des gens vont lire : `humanizer` avant de publier.
- Un site : `design-taste-frontend` pour la direction, puis `impeccable` pour les finitions.
- Avant de dire « c'est fini » : `web-design-guidelines`.

Ces consignes sont aussi dans ton [CLAUDE.md](claude-md.md) : Claude y pense souvent tout seul.

## Où ils sont

Les skills sont installés dans `~/.agents/skills`, et Claude Code les trouve par
`~/.claude/skills`. Relancer `mon-env-ia` réinstalle ceux qui manquent.

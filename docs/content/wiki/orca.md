# Visite d'Orca

Orca rassemble tout ce qu'il faut pour travailler avec des agents IA : tes projets, une copie par
tâche, des terminaux, Claude et un navigateur. La fenêtre a trois zones.

![Fenêtre d'Orca avec le projet mon-premier-site à gauche, un terminal au centre et la liste des fichiers à droite.](../../img/orca-projet.webp "À gauche tes projets, au centre l'espace de travail, à droite les fichiers et Git.")

## À gauche : projets et tâches

Chaque projet est listé avec ses worktrees en dessous. La ligne **main** est la version principale ;
chaque tâche que tu crées s'ajoute en dessous. Clique sur une ligne pour y aller.

- Le **+** qui apparaît au survol d'un projet crée une nouvelle tâche. Voir [Les worktrees](worktrees.md).
- L'icône dossier à côté de « Projects » ajoute un projet.
- Un clic droit sur une tâche propose de la supprimer quand elle est finie.

## Au centre : les onglets

Chaque tâche a ses propres onglets. Le **+** de la barre d'onglets en ouvre un nouveau :

![Menu du bouton + de la barre d'onglets : New Terminal, New Browser Tab, New Markdown, et Claude.](../../img/orca-menu-onglet.webp "Le menu + : terminal, navigateur, note Markdown ou Claude.")

- **Claude** : une session Claude Code dans le dossier de la tâche.
- **New Terminal** : un terminal, pour taper une commande toi-même.
- **New Browser Tab** : un navigateur, pour voir ton site. Voir [Le navigateur intégré](navigateur.md).
- **New Markdown** : une note, pratique pour garder des idées.

Les raccourcis clavier sont affichés à droite de chaque ligne du menu.

## À droite : fichiers et Git

Les icônes en haut du panneau changent de vue : la liste des fichiers, et l'icône de branche pour le
panneau Git, où tu relis et enregistres le travail. Voir [Le panneau Git](git-dans-orca.md).

## Les réglages utiles

Ouvre les réglages avec <kbd>⌘</kbd> <kbd>,</kbd>.

- **Agent par défaut** : Claude.
- **Yolo / Dangerously skip permissions** : laisse-le décoché tant que tu débutes. Voir
  [Permissions et modes](permissions.md).
- **Orca CLI** : active **Shell command** si la commande `orca` est introuvable dans un terminal.

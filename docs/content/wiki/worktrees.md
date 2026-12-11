# Les worktrees

Un worktree est une copie de travail du projet, sur sa propre branche. Orca en crée un par tâche :
Claude y travaille sans toucher à la version principale, et tu choisis à la fin ce que tu gardes.

## Pourquoi c'est pratique

- **Rien ne casse.** Si une tâche tourne mal, tu supprimes le worktree : `main` n'a pas bougé.
- **Plusieurs tâches en même temps.** Un Claude refait le formulaire pendant qu'un autre corrige le
  menu, chacun dans sa copie.
- **Tout est rangé.** Chaque tâche garde ses onglets, son Claude et son navigateur.

## Créer une tâche

1. Passe la souris sur le nom du projet, à gauche, et clique sur le **+**.
2. Donne un nom court qui dit ce que tu fais : `page-contact`, `corrige-menu`.
3. Laisse **Claude** comme agent, puis **Create worktree**. Claude démarre dans la tâche.

![Fenêtre « Create worktree » : projet, nom de la tâche, agent Claude, bouton Create worktree.](../../img/orca-nouveau-worktree.webp "La fenêtre de création d'une tâche.")

## Passer d'une tâche à l'autre

Clique sur la tâche dans la barre de gauche, ou utilise <kbd>⌘</kbd> <kbd>J</kbd> : tape quelques
lettres de son nom, puis Entrée.

## Finir une tâche

1. Relis et fais un commit dans le [panneau Git](git-dans-orca.md).
2. **Publish Branch**, puis une pull request à fusionner sur GitHub. Voir
   [GitHub et les pull requests](github.md).
3. Clic droit sur la tâche, puis supprime-la. Le travail est dans `main`.

> [!NOTE]
> Les fichiers d'une tâche sont dans `~/orca/workspaces/<projet>/<tâche>`, ceux de `main` dans
> `~/orca/projects/<projet>`.

## Les bonnes habitudes

- Une tâche, un worktree, une conversation avec Claude.
- Des tâches petites : une page, une correction, une fonctionnalité.
- Fusionne souvent. Une tâche ouverte depuis des semaines devient difficile à fusionner.

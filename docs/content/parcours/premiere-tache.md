# Lancer une tâche

Pour chaque nouvelle tâche, Orca crée un worktree : une copie du projet sur sa propre branche, avec
son Claude. La version principale reste intacte tant que tu n'as pas validé le travail.

## Créer le worktree

1. Passe la souris sur le nom du projet, à gauche, et clique sur le **+** qui apparaît.
2. Dans le champ du milieu, tape le nom de la tâche, par exemple `page-accueil`.
3. Laisse **Claude** comme agent et clique sur **Create worktree**.

![Fenêtre « Create worktree » : projet mon-premier-site, nom de la tâche, agent Claude, bouton Create worktree.](../../img/orca-nouveau-worktree.webp "Le nom de la tâche et l'agent : c'est tout ce qu'il faut remplir.")

## Ce qui se passe

La tâche apparaît sous **main**, et Claude démarre dedans, prêt à travailler.

![Orca avec un worktree sélectionné à gauche et Claude Code ouvert dans l'onglet central.](../../img/orca-worktree-claude.webp "La tâche apparaît sous main, avec son propre Claude.")

Tu peux ouvrir plusieurs tâches en parallèle, chacune avec son Claude. <kbd>⌘</kbd> <kbd>J</kbd>
permet de sauter de l'une à l'autre. Plus de détails dans [Les worktrees](../wiki/worktrees.md).

## À faire

- [ ] Créer le worktree `page-accueil`
- [ ] Voir Claude démarrer dans la tâche

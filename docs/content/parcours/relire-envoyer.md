# Relire et publier

Rien n'entre dans l'historique tant que tu n'as pas fait de commit. Tout se fait dans le panneau Git,
à droite.

## Enregistrer le travail

![Orca affiche les lignes ajoutées dans index.html en vert, et à droite le panneau Git avec un message de commit et le bouton Commit.](../../img/orca-commit.webp "Au centre les lignes ajoutées en vert, à droite le message et le bouton Commit.")

1. **Relis.** Clique sur l'icône de branche en haut du panneau de droite, puis sur chaque fichier
   modifié : les lignes ajoutées sont en vert, celles retirées en rouge.
2. **Prépare.** Clique sur **Stage All**.
3. **Écris le message.** Une phrase qui dit ce qui change, par exemple
   `feat: ajoute la page d'accueil`. L'icône étincelle peut le proposer pour toi.
4. **Commit.** Clique sur **Commit**.
5. **Publie.** Clique sur **Publish Branch** : la tâche part sur GitHub.

![Panneau Git d'Orca après le commit : bouton Publish Branch et liste des commits de la branche.](../../img/orca-publier.webp "Après le commit, Publish Branch envoie la branche sur GitHub.")

## Fusionner dans main

1. Demande à Claude :

   ```prompt
   Ouvre une pull request pour cette branche et donne-moi le lien.
   ```

2. Sur GitHub, relis la pull request, puis clique sur **Merge pull request**.
3. Ton travail est maintenant dans `main`. Fais un clic droit sur le worktree dans la barre de gauche
   pour le supprimer.

> [!TIP]
> C'est la boucle de tous les jours : une tâche, un worktree, une pull request. Recommence avec la
> prochaine idée.

## À faire

- [ ] Relire chaque fichier modifié
- [ ] Faire un commit avec un message clair
- [ ] Publier la branche sur GitHub
- [ ] Fusionner la pull request, puis supprimer le worktree

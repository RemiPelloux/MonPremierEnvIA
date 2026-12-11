# Le panneau Git

Le panneau Git, à droite, sert à relire ce que Claude a changé, puis à l'enregistrer dans
l'historique. Ouvre-le avec l'icône de branche en haut du panneau de droite.

![Orca affiche les lignes ajoutées en vert, et à droite le panneau Git avec le message de commit et le bouton Commit.](../../img/orca-commit.webp "Les changements au centre, le panneau Git à droite.")

## Relire

La liste montre chaque fichier modifié. Clique sur un fichier : les lignes ajoutées sont en vert,
celles retirées en rouge. Prends le temps de lire, même vite : c'est toi qui valides.

## Enregistrer : le commit

1. **Stage All** prépare tous les fichiers modifiés.
2. Écris un message court qui dit ce qui change. L'icône étincelle peut le rédiger pour toi.
3. **Commit**.

Un bon message commence par le type de changement :

| Début | Pour |
|---|---|
| `feat:` | une nouveauté (`feat: ajoute le formulaire de contact`) |
| `fix:` | une correction (`fix: le menu se ferme sur téléphone`) |
| `docs:` | du texte ou de la documentation |
| `style:` | l'apparence seulement |

## Publier

Après le commit, **Publish Branch** envoie la branche de la tâche sur GitHub. Les commits suivants
s'envoient depuis le même panneau.

![Panneau Git après le commit : bouton Publish Branch et liste des commits.](../../img/orca-publier.webp "Publish Branch envoie la tâche sur GitHub.")

Ensuite, une pull request fait entrer la tâche dans `main` : voir [GitHub et les pull requests](github.md).

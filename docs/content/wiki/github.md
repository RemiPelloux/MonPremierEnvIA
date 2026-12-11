# GitHub et les pull requests

GitHub garde une copie de tes projets en ligne. C'est ta sauvegarde, et c'est là que tu relis et
fusionnes le travail de chaque tâche.

## Envoyer un projet sur GitHub

Un projet créé dans Orca n'existe que sur ton Mac. Demande à Claude, depuis **main** :

```prompt
Crée un dépôt GitHub privé pour ce projet avec gh, puis envoie la branche main dessus. Donne-moi le lien.
```

Ou, dans un terminal, `nouveau-projet mon-site` crée tout d'un coup. Voir
[Ce qui est installé](installeur.md).

## La pull request

Une pull request (PR) est une demande pour fusionner une branche dans `main`. Elle montre tous les
changements de la tâche, pour les relire avant d'accepter.

1. Dans la tâche, après **Publish Branch**, demande à Claude : « Ouvre une pull request pour cette
   branche. »
2. Ouvre le lien. L'onglet **Files changed** montre chaque modification.
3. Tout est bon : **Merge pull request**, puis **Confirm merge**.
4. Dans Orca, supprime le worktree de la tâche.

## Récupérer un projet existant

Dans Orca, **Add project**, puis **Clone from URL**, et colle l'adresse du dépôt
(`https://github.com/…`).

## Privé ou public

Un dépôt privé n'est visible que par toi et les personnes que tu invites. Pour le rendre public :
sur GitHub, **Settings**, tout en bas **Change visibility**. Vérifie avant qu'il ne contient aucun
mot de passe.

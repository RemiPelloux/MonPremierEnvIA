# Sauvegarder sur GitHub

git garde l'historique sur ton Mac. GitHub en garde une copie en ligne : c'est ta sauvegarde, et
c'est par là que tu partages ton travail.

## Demander à Claude

Toujours sur **main**, demande-le simplement à Claude :

```prompt
Crée un dépôt GitHub privé pour ce projet avec gh, puis envoie la branche main dessus. Donne-moi le lien.
```

Claude te montre la commande `gh repo create` qu'il veut lancer et attend ta réponse. Lis-la,
accepte, et il te donne l'adresse du dépôt. Ouvre-la : tes fichiers y sont.

> [!NOTE]
> Privé veut dire que toi seule le vois. Tu pourras le rendre public plus tard dans les réglages
> du dépôt sur GitHub.

## La prochaine fois, en une fois

Dans un terminal d'Orca (le **+** des onglets, puis **New Terminal**), cette commande crée le
projet, son dépôt GitHub privé et l'ajoute dans Orca :

```sh
nouveau-projet mon-site
```

## À faire

- [ ] Demander à Claude de créer le dépôt
- [ ] Ouvrir le lien et voir mes fichiers sur GitHub

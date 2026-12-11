# Les Pelloux guidelines

Les règles de code que Claude suit dans tous tes projets. Elles sont dans
`~/.claude/pelloux-guidelines.md`, chargées par ton `CLAUDE.md`.

1. **Partir du problème.** Comprendre le besoin réel avant d'écrire du code.
2. **Réfléchir avant de coder.** Dire ses hypothèses, comparer trois approches, prendre la plus simple.
3. **Simplicité.** Le minimum de code qui règle le problème, rien « au cas où ».
4. **Modifications ciblées.** Ne toucher qu'à ce que la tâche demande.
5. **Étapes vérifiables.** Chaque étape a sa vérification. Un bug se reproduit avant d'être corrigé.
6. **Tailles limites.** Fichiers de 300 lignes au plus, fonctions de 25 lignes.
7. **Propreté.** Pas de code de debug oublié, pas de mot de passe dans les fichiers.
8. **Git.** Un commit par changement, des messages clairs, jamais de `push --force`.
9. **Faire, tester, documenter.** Une tâche n'est finie que si elle marche vraiment.
10. **Nettoyer.** Retirer ce que son propre changement a rendu inutile.

## Quand t'en servir

Si Claude part dans une usine à gaz :

```prompt
Applique les Pelloux guidelines : fais plus simple, et ne touche qu'à ce que j'ai demandé.
```

Le texte complet est
[sur GitHub](https://github.com/RemiPelloux/MonPremierEnvIA/blob/main/config/pelloux-guidelines.md).

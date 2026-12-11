# Installer en une commande

Une seule commande installe tout ce qu'il te faut, dans le bon ordre. Compte 10 à 20 minutes, surtout
du téléchargement.

## Avant de commencer

- Un Mac sous macOS 13.4 ou plus récent, branché sur secteur.
- Un compte GitHub. Pas encore de compte ? Crée-le sur [github.com/signup](https://github.com/signup).
- Un abonnement Claude Pro ou Max, pour te connecter à Claude Code.

## Lancer l'installation

1. Ouvre l'app **Terminal** : <kbd>⌘</kbd> <kbd>Espace</kbd>, tape « Terminal », puis Entrée.
2. Copie cette ligne, colle-la dans le Terminal et appuie sur Entrée :

   ```sh
   curl -fsSL https://raw.githubusercontent.com/RemiPelloux/MonPremierEnvIA/main/install.sh | bash
   ```

3. Réponds aux questions au fur et à mesure. Le reste se fait tout seul.

> [!NOTE]
> Ton mot de passe Mac est demandé une fois. Quand tu le tapes, rien ne s'affiche : c'est normal.
> Tape-le en entier, puis Entrée.

## Ce qui va se passer

L'installeur vérifie d'abord ton Mac : version de macOS, place libre, accès à internet. Ensuite il
installe :

- Homebrew, qui sert à installer les autres outils : git, GitHub CLI, Node.js ;
- Orca et Claude Code ;
- ton nom et ton e-mail pour git, puis la connexion à ton compte GitHub ;
- les skills de Claude et les Pelloux guidelines.

Le détail est dans [Ce qui est installé](../wiki/installeur.md).

## La connexion à GitHub

1. À la question « Authenticate Git with your GitHub credentials? », appuie sur Entrée.
2. Copie le code à 8 caractères affiché dans le Terminal.
3. Le navigateur s'ouvre : colle le code, puis clique sur **Authorize**.

## Le bilan

À la fin, un bilan liste ce qui est en place. Tout est vert : c'est prêt. S'il reste une ligne
rouge, relance la même commande : ce qui est déjà installé est gardé. Si ça bloque encore, regarde
[Dépannage](../wiki/depannage.md).

## À faire

- [ ] Coller la commande dans le Terminal et la laisser finir
- [ ] Connecter mon compte GitHub quand c'est demandé
- [ ] Le bilan final est tout vert

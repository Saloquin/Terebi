## Nouveautés & correctifs (v2.3.15)

- **Accélération majeure du démarrage (de ~30 s à ~1–2 s)** :
  - **Chargement paresseux des onglets** : `AppShellDesktop` ne monte plus les 8 pages simultanément dès la 1re frame ; chaque onglet n'est chargé qu'à sa première visite puis conservé en mémoire.
  - **SQLite en arrière-plan & requêtes groupées** : la base locale tourne désormais sur un isolate dédié (`NativeDatabase.createInBackground`), le nettoyage au boot est non bloquant, et les requêtes en boucle sur l'accueil (~500 requêtes) sont regroupées en un seul appel `getAllMedia()`.
  - **Accueil en `ListView.builder`** : les rangées de genres hors écran ne lancent plus 40 à 60 requêtes HTTP simultanées sur `anime-sama.tv` au démarrage ; elles se chargent uniquement au défilement.
  - **Déduplication de `_ensureDomain()` + timeout HTTP (12 s)** : un seul appel réseau partagé pour résoudre le domaine et protection contre les sockets bloqués côté Cloudflare.
  - **Tâches de fond décalées** : la synchro cloud (`fullSync`), la migration de slugs et la vérification de MAJ démarrent 2 secondes après l'affichage initial.
- **Splash screen synchronisé sur le chargement réel** :
  - `AppShell` est désormais monté sous le `SplashScreen` dès la 1re frame, la vidéo tourne en boucle fluide tant que le contenu initial de l'accueil charge, et le splash disparaît en fondu dès que tout est prêt (ni plus, ni moins).

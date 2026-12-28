## Nouveautés & correctifs (v2.3.14)

- **Migration de la base de données cloud vers le serveur auto-hébergé (`miniserver`)** :
  - **Hébergement dédié libSQL (`sqld`)** : la base de synchronisation et de comptes utilisateurs est désormais hébergée sur `https://terebi-db.saloquin.com` (Docker `libsql-server` derrière Cloudflare Tunnel avec authentification JWT Ed25519).
  - **Migration intégrale sans perte** : l'ensemble des comptes, sessions, bibliothèques, progressions d'épisodes et historiques de visionnage ont été transférés à l'identique.

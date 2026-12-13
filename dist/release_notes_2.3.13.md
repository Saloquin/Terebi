## Nouveautés & correctifs (v2.3.13)

- **Migration vers le nouveau domaine `anime-sama.tv`** :
  - **Mise à jour du domaine principal** : passage de `anime-sama.to` vers `anime-sama.tv` pour l'ensemble du scraping (catalogue, accueil, planning, fiches, saisons/épisodes et health-check réseau).
  - **Protection anti-page `/transfert/`** : lors d'un futur changement de TLD, l'ancien domaine qui renvoie une redirection 302 vers `/transfert/` (code HTTP 200 sans contenu catalogue) est désormais automatiquement rejeté par `resolveCurrentDomain`, permettant de basculer sans blocage vers le domaine actif.

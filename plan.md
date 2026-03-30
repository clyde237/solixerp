# Plan d'implementation du noyau SolixERP (backend-first)

Date: 30 mars 2026
Statut: Proposition executable

## Decision de sequence

Recommandation: commencer par le backend (connexion DB + socle Core), puis construire le frontend React en parallele controle.

Pourquoi:
- La base de donnees est deja creee: il faut securiser le contrat API/DB rapidement.
- Les regles metier Core (auth, RBAC, multi-company, audit) sont critiques et doivent etre stables avant les ecrans.
- Le frontend pourra se brancher sur des endpoints reels et eviter des reworks.

## Option retenue

1. Backend Core prioritaire (Semaine 1 a 3)
2. Frontend React shell en parallele leger (Semaine 2 a 4)
3. Integration API/UI + hardening (Semaine 4 a 6)

## Plan detaille

### Phase 1 - Backend Core + connexion DB

Objectif: avoir un socle API fonctionnel connecte a PostgreSQL.

- Creer la couche DB SQLAlchemy/psycopg:
  - `backend/src/solixerp/shared/db/engine.py`
  - `backend/src/solixerp/shared/db/session.py`
  - `backend/src/solixerp/shared/db/base.py`
- Config centralisee:
  - finaliser `backend/src/solixerp/core/config/settings.py`
  - chargement `.env`
- Ajouter un healthcheck DB:
  - `GET /api/v1/core/health/db`
- Ajouter gestion erreurs globale (API exception handlers)
- Journalisation minimale (request id + latence)

Definition of done:
- L'API demarre en local.
- Connexion DB verifiee par endpoint.
- Structure de base testee par tests unitaires/integration.

### Phase 2 - Core metier (MVP noyau)

Objectif: exposer les fonctions minimales du noyau.

- Auth:
  - login, refresh token, logout
  - hash/verif password
- Users/Companies:
  - lecture profil courant
  - switch company (via `user_companies`)
- RBAC:
  - middleware permission check
  - endpoint de test de permission
- Module loader:
  - detection des `manifest.json` dans `modules/`
  - endpoint `GET /api/v1/core/modules`
- Audit:
  - creation automatique de traces sur operations critiques

Definition of done:
- Flux login -> token -> endpoint protege fonctionne.
- Permissions appliquees sur au moins 2 routes protegees.
- Liste des modules metiers remontee par API.

### Phase 3 - Frontend React (a creer)

Objectif: initialiser un vrai projet React (actuellement absent).

- Initialiser frontend React + TypeScript (`Vite` recommande)
- Installer stack de base:
  - React Router
  - React Query
  - Axios/fetch client
  - state auth (ex: Zustand ou Context)
- Construire shell applicatif:
  - login page
  - layout (sidebar/header)
  - garde de routes par auth
  - page modules (liste depuis API Core)

Definition of done:
- Projet React compilable.
- Auth front connectee au backend.
- Navigation de base operationnelle.

### Phase 4 - Integration et qualite

- Contrat API documente (OpenAPI)
- Tests backend:
  - unitaires Core
  - integration auth/rbac
- Tests frontend:
  - tests composants critiques
- Scripts DX:
  - `scripts/setup/bootstrap_local.ps1`
  - script run backend + run frontend

Definition of done:
- Parcours demo: login -> dashboard -> modules -> logout.
- CI locale basique (lint + tests) executable.

## Livrables immediats

1. Backend connecte DB + auth minimal
2. Frontend React initialise et branche
3. Documentation d'execution locale (sans Docker)

## Risques et garde-fous

- Risque: demarrer par UI sans contrat API stable
  - Mitigation: backend-first et endpoints MVP figes avant gros UI
- Risque: incoherence permissions
  - Mitigation: tests integration RBAC des le debut
- Risque: dettes techniques rapides
  - Mitigation: conventions de code + structure modules stricte

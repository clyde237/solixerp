# SolixERP

Structure initiale du projet ERP modulaire orientee Core + modules metiers.

## Repertoires racine

- `backend/` : API, logique core, acces DB, workers
- `frontend/` : interface utilisateur (shell web)
- `modules/` : modules metiers installables (crm, sales, accounting, etc.)
- `infra/` : variables d'environnement et configuration locale
- `docs/` : architecture, conventions, docs API
- `scripts/` : scripts setup, db, dev

## Demarrage rapide (phase socle)

1. Copier `infra/env/.env.example` vers `.env` et ajuster les variables.
2. Creer un environnement virtuel Python local pour le backend.
3. Charger le schema core SQL dans PostgreSQL local.
4. Demarrer l'API en local depuis `scripts/dev/run_api.ps1`.
5. Ajouter les migrations de modules dans `backend/database/migrations/modules`.


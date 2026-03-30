# Contexte projet et etat actuel

Date: 30 mars 2026
Projet: SolixERP

## Resume executif

- Le CDC est present et analyse (`CDC.md`).
- Le schema SQL Core est present et ajuste (`solixerp_core.sql`).
- La base de donnees et les tables sont deja creees.
- Le repo a une structure initiale backend/modules/docs/scripts.
- **Phase 1 terminee**: Couche DB + API connectee + healthcheck.
- Le frontend React n'est PAS encore initialise.

## Etat actuel par composant

### 1) Base de donnees

Statut: pret (cree cote DB).

References:
- `solixerp_core.sql`
- `backend/database/schema/core/001_solixerp_core.sql`

Corrections deja appliquees au SQL:
- unicite roles globaux (`company_id IS NULL`)
- coherence `user_roles` -> `user_companies`
- trigger `updated_at` idempotent
- hash admin genere via `crypt(..., gen_salt(...))`

### 2) Backend

**Statut: Phase 1 terminee** ✅

Present:
- `backend/src/solixerp/main.py` - FastAPI app avec exception handlers + logging
- `backend/src/solixerp/api/v1/router.py` - routes ping + health DB
- `backend/src/solixerp/core/config/settings.py` - configuration centralisee avec infos DB
- `backend/src/solixerp/shared/db/engine.py` - AsyncEngine + sessionmaker
- `backend/src/solixerp/shared/db/base.py` - Base declarative
- `backend/src/solixerp/shared/db/models/` - placeholder models
- `backend/src/solixerp/core/exceptions.py` - exceptions personnalisees
- `backend/pyproject.toml` - dependances (fastapi, sqlalchemy, asyncpg, etc.)

Endpoints disponibles:
- `GET /health` - healthcheck global
- `GET /api/v1/core/ping` - ping Core
- `GET /api/v1/core/health/db` - test connexion PostgreSQL

Manquant:
- auth JWT + refresh token
- RBAC middleware + permissions
- services metier
- tests backend

### 3) Frontend

Statut: non demarre techniquement.

Present:
- dossier `frontend/` + README

Manquant:
- initialisation projet React (Vite/CRA)
- routing/layout/pages
- client API/auth state

### 4) Modules metiers

Statut: structure creee, logique non implementee.

Present:
- dossiers modules: `crm`, `sales`, `purchases`, `inventory`, `accounting`, `hr_payroll`, `projects`, `reporting`
- `manifest.json` par module
- template `modules/_templates/module_scaffold`

Manquant:
- migrations metier
- models/services/apis des modules

### 5) Dev local

Statut: pret.

Present:
- `scripts/setup/bootstrap_local.ps1`
- `scripts/dev/run_api.ps1`
- `scripts/db/init_core.ps1`
- `infra/env/.env.example`

Comment lancer le backend:
```powershell
cd backend
$env:PYTHONPATH="src"
uvicorn solixerp.main:app --host 0.0.0.0 --port 8000 --reload
```

## Decision produit/tech recommandee

- Commencer par backend + connexion DB (noyau API stable).
- Lancer React juste apres pour brancher sur endpoints reels.
- Construire ensuite les ecrans Core avant les modules metiers.

## Prochaines actions concretes (ordre)

1. ~~Implementer la couche DB backend (engine/session/base)~~ - **TERMINE**
2. Implementer auth JWT + refresh token + profil courant
3. Implementer RBAC middleware + verification permission
4. Initialiser frontend React TypeScript (Vite) et brancher login
5. Ajouter tests integration backend sur auth/RBAC

## Definition du "pret a developper"

Le projet sera considere pret a developper les modules metiers quand:
- API Core auth/RBAC/company est stable,
- frontend React shell est operationnel,
- conventions de modules sont appliquees,
- tests de base passent localement.

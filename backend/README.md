# Backend SolixERP

## Socle Core

Le socle est organise dans `src/solixerp/core` :
- auth
- rbac
- company
- config
- notifications
- sequences
- taxes
- audit
- files
- settings
- tenancy

## Modules metiers

Le backend charge les modules depuis le repertoire racine `modules/` via `core/module_loader.py`.

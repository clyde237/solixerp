# SolixERP architecture overview

Core services live in backend `src/solixerp/core`.
Business modules are externalized in root `modules/` and loaded via module manifest.
Database baseline starts from `backend/database/schema/core/001_solixerp_core.sql`.

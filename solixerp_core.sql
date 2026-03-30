-- ============================================================
--  SolixERP — Schéma de base de données CORE (Socle)
--  Version : 1.0.0
--  Moteur   : PostgreSQL 15+
--  Encodage : UTF-8
--  Auteur   : Architecture SolixERP
--  Date     : 27 mars 2026
-- ============================================================
--
--  Ce fichier crée l'intégralité du socle Core sur lequel
--  tous les modules (Ventes, Achats, Stocks, Comptabilité,
--  RH, Projets…) viennent se greffer.
--
--  Ordre de création :
--   0. Extensions PostgreSQL
--   1. Types énumérés (ENUM)
--   2. Devises
--   3. Langues
--   4. Sociétés (multi-company)
--   5. Exercices fiscaux
--   6. Modules installés
--   7. Utilisateurs & authentification
--   8. Rôles & permissions (RBAC)
--   9. Liaisons utilisateurs ↔ rôles ↔ sociétés
--  10. Tokens de rafraîchissement JWT
--  11. Séquences de numérotation
--  12. Taxes (TVA, CAC, IS, IGS…)
--  13. Règles d'enregistrement (Record Rules)
--  14. Notifications
--  15. Fichiers / Pièces jointes
--  16. Journal d'audit
--  17. Paramètres système par société
--  18. Index & contraintes finaux
--  19. Données d'amorçage (seed)
-- ============================================================

BEGIN;

-- ============================================================
-- 0. EXTENSIONS POSTGRESQL
-- ============================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";      -- uuid_generate_v4() (compatibilité)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";       -- crypt() pour bcrypt
CREATE EXTENSION IF NOT EXISTS "unaccent";        -- recherche insensible aux accents
CREATE EXTENSION IF NOT EXISTS "pg_trgm";         -- recherche full-text trigrammes

-- ============================================================
-- 1. TYPES ÉNUMÉRÉS
-- ============================================================

-- Statuts génériques utilisés dans plusieurs modules
CREATE TYPE generic_status AS ENUM (
    'draft',        -- Brouillon
    'confirmed',    -- Confirmé
    'validated',    -- Validé / Comptabilisé
    'cancelled',    -- Annulé
    'archived'      -- Archivé
);

-- Type d'utilisateur
CREATE TYPE user_type AS ENUM (
    'internal',     -- Employé / utilisateur interne
    'portal',       -- Client avec accès portail (Phase 2)
    'api',          -- Compte de service API
    'super_admin'   -- Super-administrateur système
);

-- Type de partenaire (utilisé dans le module Partenaires)
CREATE TYPE partner_type AS ENUM (
    'customer',     -- Client
    'vendor',       -- Fournisseur
    'both',         -- Client et fournisseur
    'individual',   -- Particulier
    'company'       -- Entreprise
);

-- Type de société (entité légale)
CREATE TYPE company_type AS ENUM (
    'sa',           -- Société Anonyme
    'sarl',         -- SARL
    'sas',          -- SAS
    'ei',           -- Entreprise Individuelle
    'snc',          -- Société en Nom Collectif
    'ong',          -- ONG / Association
    'public'        -- Établissement public
);

-- Régime fiscal camerounais
CREATE TYPE fiscal_regime AS ENUM (
    'reel_normal',      -- Régime du réel (CA > 50M FCFA)
    'reel_simplifie',   -- Régime du réel simplifié (CA 10–50M FCFA)
    'igs',              -- Impôt Général Synthétique (CA < 10M FCFA)
    'liberal'           -- Professions libérales
);

-- Type de taxe
CREATE TYPE tax_type AS ENUM (
    'tva',          -- Taxe sur la Valeur Ajoutée (17,5 %)
    'cac',          -- Centimes Additionnels Communaux (10 % sur TVA)
    'is',           -- Impôt sur les Sociétés (30 %)
    'irpp',         -- Impôt sur le Revenu des Personnes Physiques
    'igs',          -- Impôt Général Synthétique
    'retenue',      -- Retenue à la source (5,5 %, 16,5 %…)
    'withholding',  -- Précompte / retenue générique
    'custom'        -- Taxe personnalisée
);

-- Calcul de la taxe
CREATE TYPE tax_computation AS ENUM (
    'percent',          -- Pourcentage du montant HT
    'fixed',            -- Montant fixe
    'percent_of_tax'    -- Pourcentage d'une autre taxe (ex. CAC sur TVA)
);

-- Portée de la taxe
CREATE TYPE tax_scope AS ENUM (
    'sale',         -- Ventes uniquement
    'purchase',     -- Achats uniquement
    'all'           -- Ventes et achats
);

-- Type de notification
CREATE TYPE notification_type AS ENUM (
    'info',
    'success',
    'warning',
    'error',
    'system'
);

-- Canal de notification
CREATE TYPE notification_channel AS ENUM (
    'in_app',
    'email',
    'webhook',
    'sms'
);

-- Type d'action d'audit
CREATE TYPE audit_action AS ENUM (
    'CREATE',
    'READ',
    'UPDATE',
    'DELETE',
    'VALIDATE',
    'CANCEL',
    'APPROVE',
    'REJECT',
    'LOGIN',
    'LOGOUT',
    'LOGIN_FAILED',
    'EXPORT',
    'IMPORT',
    'INSTALL',
    'UNINSTALL',
    'CONFIG_CHANGE'
);

-- Statut d'un exercice fiscal
CREATE TYPE fiscal_year_status AS ENUM (
    'open',
    'closed',
    'locked'
);

-- Statut d'installation d'un module
CREATE TYPE module_status AS ENUM (
    'installed',
    'uninstalled',
    'to_install',
    'to_upgrade',
    'to_remove'
);

-- Type de séquence
CREATE TYPE sequence_padding AS ENUM (
    'none',
    'left_zero'
);

-- ============================================================
-- 2. DEVISES
-- ============================================================

CREATE TABLE currencies (
    id              SERIAL          PRIMARY KEY,
    uuid            UUID            NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    name            VARCHAR(64)     NOT NULL,
    symbol          VARCHAR(8)      NOT NULL,
    iso_code        CHAR(3)         NOT NULL UNIQUE,    -- ISO 4217 : XAF, EUR, USD…
    decimal_places  SMALLINT        NOT NULL DEFAULT 2,
    rounding        NUMERIC(10,6)   NOT NULL DEFAULT 0.01,
    active          BOOLEAN         NOT NULL DEFAULT TRUE,
    is_base         BOOLEAN         NOT NULL DEFAULT FALSE,  -- TRUE pour XAF (devise de base)
    -- Taux de change par rapport à la devise de base (mis à jour manuellement ou via API)
    rate            NUMERIC(18,6)   NOT NULL DEFAULT 1.000000,
    rate_date       DATE,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE currencies IS 'Référentiel des devises. La devise de base est le Franc CFA (XAF).';
COMMENT ON COLUMN currencies.is_base IS 'TRUE uniquement pour XAF — devise pivot de SolixERP.';

-- ============================================================
-- 3. LANGUES
-- ============================================================

CREATE TABLE languages (
    id              SERIAL          PRIMARY KEY,
    uuid            UUID            NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    name            VARCHAR(64)     NOT NULL,              -- "Français (Cameroun)"
    code            VARCHAR(10)     NOT NULL UNIQUE,       -- "fr_CM", "en_CM"
    iso_code        CHAR(2)         NOT NULL,              -- "fr", "en"
    date_format     VARCHAR(32)     NOT NULL DEFAULT 'dd/MM/yyyy',
    time_format     VARCHAR(32)     NOT NULL DEFAULT 'HH:mm:ss',
    direction       CHAR(3)         NOT NULL DEFAULT 'ltr' CHECK (direction IN ('ltr','rtl')),
    active          BOOLEAN         NOT NULL DEFAULT TRUE,
    is_default      BOOLEAN         NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE languages IS 'Langues supportées par SolixERP (fr_CM par défaut).';

-- ============================================================
-- 4. SOCIÉTÉS (MULTI-COMPANY)
-- ============================================================

CREATE TABLE companies (
    id                  SERIAL              PRIMARY KEY,
    uuid                UUID                NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    -- Identité légale
    name                VARCHAR(255)        NOT NULL,
    trade_name          VARCHAR(255),                       -- Nom commercial (si différent)
    company_type        company_type        NOT NULL DEFAULT 'sarl',
    niu                 VARCHAR(20)         UNIQUE,         -- Numéro d'Identifiant Unique (fiscal)
    rccm                VARCHAR(30),                        -- Registre Commerce & Crédit Mobilier
    -- Coordonnées
    street              VARCHAR(255),
    street2             VARCHAR(255),
    city                VARCHAR(100),
    state               VARCHAR(100),
    zip                 VARCHAR(20),
    country_code        CHAR(2)             NOT NULL DEFAULT 'CM',
    phone               VARCHAR(30),
    mobile              VARCHAR(30),
    email               VARCHAR(255),
    website             VARCHAR(255),
    -- Paramètres fiscaux
    fiscal_regime       fiscal_regime       NOT NULL DEFAULT 'reel_normal',
    vat_number          VARCHAR(30),                        -- Numéro TVA (= NIU au Cameroun)
    -- Paramètres comptables
    currency_id         INTEGER             NOT NULL REFERENCES currencies(id),
    language_id         INTEGER             NOT NULL REFERENCES languages(id),
    timezone            VARCHAR(64)         NOT NULL DEFAULT 'Africa/Douala',
    -- Paramètres opérationnels
    logo_url            VARCHAR(500),
    favicon_url         VARCHAR(500),
    parent_id           INTEGER             REFERENCES companies(id) ON DELETE SET NULL,
    active              BOOLEAN             NOT NULL DEFAULT TRUE,
    -- Métadonnées
    created_at          TIMESTAMPTZ         NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ         NOT NULL DEFAULT NOW(),
    created_by          INTEGER,                            -- FK vers users (ajoutée après)
    updated_by          INTEGER
);

COMMENT ON TABLE companies IS 'Entités juridiques gérées dans SolixERP. Supporte la multi-société (parent_id pour filiales).';
COMMENT ON COLUMN companies.niu IS 'Numéro Identifiant Unique — identifiant fiscal camerounais.';
COMMENT ON COLUMN companies.parent_id IS 'Société mère pour structure groupe.';

-- ============================================================
-- 5. EXERCICES FISCAUX
-- ============================================================

CREATE TABLE fiscal_years (
    id              SERIAL              PRIMARY KEY,
    uuid            UUID                NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    company_id      INTEGER             NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    name            VARCHAR(64)         NOT NULL,           -- Ex: "Exercice 2026"
    code            VARCHAR(20)         NOT NULL,           -- Ex: "FY2026"
    date_start      DATE                NOT NULL,
    date_end        DATE                NOT NULL,
    status          fiscal_year_status  NOT NULL DEFAULT 'open',
    is_default      BOOLEAN             NOT NULL DEFAULT FALSE,
    locked_at       TIMESTAMPTZ,
    locked_by       INTEGER,                                -- FK users
    created_at      TIMESTAMPTZ         NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ         NOT NULL DEFAULT NOW(),
    created_by      INTEGER,
    updated_by      INTEGER,
    CONSTRAINT fy_dates_check   CHECK (date_end > date_start),
    CONSTRAINT fy_unique_code   UNIQUE (company_id, code)
);

COMMENT ON TABLE fiscal_years IS 'Exercices comptables par société. Un seul exercice "default" ouvert à la fois.';

-- ============================================================
-- 6. MODULES INSTALLÉS
-- ============================================================

CREATE TABLE installed_modules (
    id              SERIAL          PRIMARY KEY,
    uuid            UUID            NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    technical_name  VARCHAR(64)     NOT NULL UNIQUE,        -- "core", "sales", "accounting"…
    display_name    VARCHAR(128)    NOT NULL,
    version         VARCHAR(20)     NOT NULL DEFAULT '1.0.0',
    category        VARCHAR(64),                            -- "Sales", "Accounting", "HR"…
    summary         TEXT,
    description     TEXT,
    author          VARCHAR(128)    NOT NULL DEFAULT 'SolixERP Team',
    license         VARCHAR(32)     NOT NULL DEFAULT 'LGPL-3',
    depends         JSONB           NOT NULL DEFAULT '[]',  -- ["core","inventory"]
    auto_install    BOOLEAN         NOT NULL DEFAULT FALSE,
    installable     BOOLEAN         NOT NULL DEFAULT TRUE,
    status          module_status   NOT NULL DEFAULT 'installed',
    installed_at    TIMESTAMPTZ,
    upgraded_at     TIMESTAMPTZ,
    manifest        JSONB           NOT NULL DEFAULT '{}',  -- manifest.json complet en cache
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE installed_modules IS 'Registre des modules SolixERP. Géré par le module_loader.py au démarrage.';

-- ============================================================
-- 7. UTILISATEURS & AUTHENTIFICATION
-- ============================================================

CREATE TABLE users (
    id                      SERIAL          PRIMARY KEY,
    uuid                    UUID            NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    -- Identité
    first_name              VARCHAR(100)    NOT NULL,
    last_name               VARCHAR(100)    NOT NULL,
    email                   VARCHAR(255)    NOT NULL UNIQUE,
    phone                   VARCHAR(30),
    avatar_url              VARCHAR(500),
    -- Authentification
    password_hash           VARCHAR(255)    NOT NULL,       -- bcrypt cost=12
    user_type               user_type       NOT NULL DEFAULT 'internal',
    -- Société principale (accès multi-société via user_companies)
    company_id              INTEGER         NOT NULL REFERENCES companies(id),
    language_id             INTEGER         REFERENCES languages(id),
    timezone                VARCHAR(64)     NOT NULL DEFAULT 'Africa/Douala',
    -- Statut du compte
    active                  BOOLEAN         NOT NULL DEFAULT TRUE,
    is_verified             BOOLEAN         NOT NULL DEFAULT FALSE,
    email_verified_at       TIMESTAMPTZ,
    -- MFA (TOTP)
    mfa_enabled             BOOLEAN         NOT NULL DEFAULT FALSE,
    mfa_secret              VARCHAR(64),                    -- Chiffré AES-256 en base
    -- Sécurité
    failed_login_attempts   SMALLINT        NOT NULL DEFAULT 0,
    locked_until            TIMESTAMPTZ,                    -- Verrouillage après 5 tentatives
    last_login_at           TIMESTAMPTZ,
    last_login_ip           INET,
    password_changed_at     TIMESTAMPTZ,
    must_change_password    BOOLEAN         NOT NULL DEFAULT FALSE,
    -- Préférences UI
    ui_preferences          JSONB           NOT NULL DEFAULT '{}',
    -- Métadonnées
    created_at              TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    created_by              INTEGER         REFERENCES users(id) ON DELETE SET NULL,
    updated_by              INTEGER         REFERENCES users(id) ON DELETE SET NULL,
    -- Soft delete
    deleted_at              TIMESTAMPTZ,
    deleted_by              INTEGER         REFERENCES users(id) ON DELETE SET NULL
);

COMMENT ON TABLE users IS 'Comptes utilisateurs SolixERP. Supporte bcrypt, MFA TOTP, verrouillage après 5 tentatives.';
COMMENT ON COLUMN users.mfa_secret IS 'Secret TOTP chiffré AES-256 au repos.';
COMMENT ON COLUMN users.ui_preferences IS 'Préférences JSON : theme, sidebar_collapsed, language override…';

-- Fermeture de la FK circulaire sur companies
ALTER TABLE companies ADD CONSTRAINT fk_companies_created_by
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL;
ALTER TABLE companies ADD CONSTRAINT fk_companies_updated_by
    FOREIGN KEY (updated_by) REFERENCES users(id) ON DELETE SET NULL;

-- ============================================================
-- 8. RÔLES & PERMISSIONS (RBAC)
-- ============================================================

CREATE TABLE roles (
    id              SERIAL          PRIMARY KEY,
    uuid            UUID            NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    company_id      INTEGER         REFERENCES companies(id) ON DELETE CASCADE,  -- NULL = rôle global
    name            VARCHAR(64)     NOT NULL,               -- "super_admin", "accountant"…
    display_name    VARCHAR(128)    NOT NULL,
    description     TEXT,
    is_system       BOOLEAN         NOT NULL DEFAULT FALSE, -- TRUE = rôle non modifiable
    active          BOOLEAN         NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    created_by      INTEGER         REFERENCES users(id) ON DELETE SET NULL,
    CONSTRAINT roles_name_company_unique UNIQUE (company_id, name)
);

COMMENT ON TABLE roles IS 'Rôles RBAC. is_system=TRUE pour les rôles pré-définis (super_admin, accountant…).';

CREATE TABLE permissions (
    id              SERIAL          PRIMARY KEY,
    uuid            UUID            NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    -- Format : module.objet.action  ex: "sales.invoice.validate"
    code            VARCHAR(128)    NOT NULL UNIQUE,
    module          VARCHAR(64)     NOT NULL,               -- "sales", "accounting", "hr"…
    resource        VARCHAR(64)     NOT NULL,               -- "invoice", "payslip"…
    action          VARCHAR(64)     NOT NULL,               -- "create", "read", "update", "delete", "validate"…
    description     TEXT,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE permissions IS 'Permissions atomiques au format module.ressource.action.';

CREATE TABLE role_permissions (
    role_id         INTEGER         NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    permission_id   INTEGER         NOT NULL REFERENCES permissions(id) ON DELETE CASCADE,
    granted_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    granted_by      INTEGER         REFERENCES users(id) ON DELETE SET NULL,
    PRIMARY KEY (role_id, permission_id)
);

COMMENT ON TABLE role_permissions IS 'Association rôles ↔ permissions (N:M).';

-- ============================================================
-- 9. LIAISONS UTILISATEURS ↔ RÔLES ↔ SOCIÉTÉS
-- ============================================================

-- Accès multi-société d'un utilisateur
CREATE TABLE user_companies (
    user_id         INTEGER         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    company_id      INTEGER         NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    is_default      BOOLEAN         NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, company_id)
);

COMMENT ON TABLE user_companies IS 'Un utilisateur peut accéder à plusieurs sociétés. is_default = société active au login.';

-- Attribution de rôles à un utilisateur (dans le contexte d'une société)
CREATE TABLE user_roles (
    user_id         INTEGER         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role_id         INTEGER         NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    company_id      INTEGER         NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    valid_from      DATE,
    valid_until     DATE,
    granted_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    granted_by      INTEGER         REFERENCES users(id) ON DELETE SET NULL,
    PRIMARY KEY (user_id, role_id, company_id)
);

COMMENT ON TABLE user_roles IS 'Affectation de rôles à un utilisateur, par société. Supporte la validité temporelle.';

-- Cohérence multi-société :
-- un rôle ne peut être accordé à un utilisateur que dans une société
-- à laquelle cet utilisateur a déjà accès.
ALTER TABLE user_roles
ADD CONSTRAINT fk_user_roles_user_company
FOREIGN KEY (user_id, company_id)
REFERENCES user_companies(user_id, company_id)
ON DELETE CASCADE;

-- Règles d'enregistrement (Record Rules) — filtrage des données par rôle
CREATE TABLE record_rules (
    id              SERIAL          PRIMARY KEY,
    uuid            UUID            NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    name            VARCHAR(128)    NOT NULL,
    model_name      VARCHAR(128)    NOT NULL,               -- "Quote", "Invoice", "Employee"…
    -- Filtre JSON type SQLAlchemy domain : [["user_id","=","current_user.id"]]
    domain          JSONB           NOT NULL DEFAULT '[]',
    role_id         INTEGER         REFERENCES roles(id) ON DELETE CASCADE,
    perm_read       BOOLEAN         NOT NULL DEFAULT TRUE,
    perm_write      BOOLEAN         NOT NULL DEFAULT FALSE,
    perm_create     BOOLEAN         NOT NULL DEFAULT FALSE,
    perm_delete     BOOLEAN         NOT NULL DEFAULT FALSE,
    global          BOOLEAN         NOT NULL DEFAULT FALSE, -- TRUE = s'applique à tous les rôles
    active          BOOLEAN         NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    created_by      INTEGER         REFERENCES users(id) ON DELETE SET NULL
);

COMMENT ON TABLE record_rules IS 'Règles de filtrage des données au niveau ligne (Row-Level Security applicatif).';

-- ============================================================
-- 10. TOKENS DE RAFRAÎCHISSEMENT JWT
-- ============================================================

CREATE TABLE refresh_tokens (
    id              SERIAL          PRIMARY KEY,
    uuid            UUID            NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    user_id         INTEGER         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash      VARCHAR(255)    NOT NULL UNIQUE,        -- SHA-256 du token brut
    expires_at      TIMESTAMPTZ     NOT NULL,               -- NOW() + 30 jours
    revoked         BOOLEAN         NOT NULL DEFAULT FALSE,
    revoked_at      TIMESTAMPTZ,
    revoked_reason  VARCHAR(64),                            -- "logout", "password_change", "admin"
    -- Contexte de création
    issued_ip       INET,
    user_agent      TEXT,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE refresh_tokens IS 'Refresh tokens JWT. Révocables individuellement. Durée de vie : 30 jours.';

-- ============================================================
-- 11. SÉQUENCES DE NUMÉROTATION
-- ============================================================

CREATE TABLE sequences (
    id              SERIAL          PRIMARY KEY,
    uuid            UUID            NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    company_id      INTEGER         NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    name            VARCHAR(128)    NOT NULL,               -- "Numérotation des factures"
    code            VARCHAR(64)     NOT NULL,               -- "INVOICE", "QUOTE", "PO"…
    prefix          VARCHAR(32),                            -- "FAC", "DEV", "BC"…
    suffix          VARCHAR(32),
    padding         SMALLINT        NOT NULL DEFAULT 5,     -- 00001, 00042…
    next_number     INTEGER         NOT NULL DEFAULT 1,
    -- Remise à zéro
    reset_frequency VARCHAR(16)     NOT NULL DEFAULT 'year' CHECK (reset_frequency IN ('never','year','month','day')),
    last_reset_date DATE,
    -- Exemples : "FAC2026-00001", "DEV-00042"
    separator       VARCHAR(4)      NOT NULL DEFAULT '-',
    include_year    BOOLEAN         NOT NULL DEFAULT TRUE,
    active          BOOLEAN         NOT NULL DEFAULT TRUE,
    locked          BOOLEAN         NOT NULL DEFAULT FALSE, -- Vrai après première utilisation
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    created_by      INTEGER         REFERENCES users(id) ON DELETE SET NULL,
    CONSTRAINT seq_code_company_unique UNIQUE (company_id, code)
);

COMMENT ON TABLE sequences IS 'Moteur de numérotation automatique. Séquentielle, sans rupture, immuable après utilisation.';

-- ============================================================
-- 12. TAXES (TVA, CAC, IS, RETENUES…)
-- ============================================================

CREATE TABLE taxes (
    id                  SERIAL          PRIMARY KEY,
    uuid                UUID            NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    company_id          INTEGER         NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    name                VARCHAR(128)    NOT NULL,           -- "TVA 17,5 %", "CAC 10 %", "IS 30 %"
    description         TEXT,
    tax_type            tax_type        NOT NULL,
    computation         tax_computation NOT NULL DEFAULT 'percent',
    scope               tax_scope       NOT NULL DEFAULT 'all',
    -- Taux ou montant
    amount              NUMERIC(10,4)   NOT NULL DEFAULT 0, -- 17.5 pour TVA, 10 pour CAC…
    -- Pour tax_computation = 'percent_of_tax' : référence à la taxe de base
    parent_tax_id       INTEGER         REFERENCES taxes(id) ON DELETE SET NULL,
    -- Comptes comptables (FK vers accounting.accounts — ajoutés par le module compta)
    account_id          INTEGER,                            -- Compte de collecte TVA
    account_refund_id   INTEGER,                            -- Compte TVA déductible
    -- Applicabilité
    include_in_price    BOOLEAN         NOT NULL DEFAULT FALSE,  -- Taxe incluse dans le prix
    active              BOOLEAN         NOT NULL DEFAULT TRUE,
    -- Conformité camerounaise
    is_cameroon_tva     BOOLEAN         NOT NULL DEFAULT FALSE,
    is_cameroon_cac     BOOLEAN         NOT NULL DEFAULT FALSE,
    fiscal_code         VARCHAR(32),                        -- Code DGI pour déclarations
    created_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    created_by          INTEGER         REFERENCES users(id) ON DELETE SET NULL,
    updated_by          INTEGER         REFERENCES users(id) ON DELETE SET NULL
);

COMMENT ON TABLE taxes IS 'Configuration des taxes : TVA 17,5 %, CAC 10 %, IS 30 %, IRPP, retenues à la source, IGS.';
COMMENT ON COLUMN taxes.parent_tax_id IS 'Pour le CAC : parent_tax_id → TVA (CAC = 10 % de la TVA).';
COMMENT ON COLUMN taxes.include_in_price IS 'Si TRUE, le prix affiché est TTC (non usité pour la TVA au Cameroun en B2B).';

-- ============================================================
-- 13. NOTIFICATIONS
-- ============================================================

CREATE TABLE notifications (
    id              BIGSERIAL       PRIMARY KEY,
    uuid            UUID            NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    company_id      INTEGER         NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    -- Destinataire (NULL = broadcast à tous les utilisateurs de la société)
    user_id         INTEGER         REFERENCES users(id) ON DELETE CASCADE,
    -- Contenu
    type            notification_type   NOT NULL DEFAULT 'info',
    channel         notification_channel NOT NULL DEFAULT 'in_app',
    title           VARCHAR(255)    NOT NULL,
    body            TEXT,
    action_url      VARCHAR(500),                           -- Lien vers l'enregistrement concerné
    -- Contexte métier
    module          VARCHAR(64),                            -- "sales", "hr"…
    model_name      VARCHAR(128),                           -- "Invoice", "Leave"…
    record_id       INTEGER,
    -- Lifecycle
    is_read         BOOLEAN         NOT NULL DEFAULT FALSE,
    read_at         TIMESTAMPTZ,
    sent_at         TIMESTAMPTZ,
    -- Métadonnées additionnelles (payload webhook, etc.)
    metadata        JSONB           NOT NULL DEFAULT '{}',
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE notifications IS 'Notifications in-app, email, webhook, SMS. user_id NULL = broadcast société.';

-- ============================================================
-- 14. FICHIERS / PIÈCES JOINTES
-- ============================================================

CREATE TABLE file_attachments (
    id              BIGSERIAL       PRIMARY KEY,
    uuid            UUID            NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    company_id      INTEGER         NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    -- Référence polymorphique vers n'importe quel modèle
    model_name      VARCHAR(128)    NOT NULL,               -- "Invoice", "Employee", "Company"…
    record_id       INTEGER         NOT NULL,
    -- Fichier
    filename        VARCHAR(255)    NOT NULL,               -- Nom original
    stored_name     VARCHAR(255)    NOT NULL,               -- Nom en stockage (UUID-based)
    mime_type       VARCHAR(128)    NOT NULL,
    size_bytes      BIGINT          NOT NULL DEFAULT 0,
    -- Localisation (local | s3 | minio)
    storage_type    VARCHAR(16)     NOT NULL DEFAULT 'local',
    storage_path    VARCHAR(500)    NOT NULL,               -- Chemin ou clé S3
    storage_url     VARCHAR(500),                           -- URL publique temporaire
    -- Checksum pour intégrité
    checksum_md5    VARCHAR(32),
    -- Métadonnées
    description     VARCHAR(255),
    is_public       BOOLEAN         NOT NULL DEFAULT FALSE,
    active          BOOLEAN         NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    created_by      INTEGER         REFERENCES users(id) ON DELETE SET NULL
);

COMMENT ON TABLE file_attachments IS 'Pièces jointes attachées à n''importe quel modèle (polymorphisme par model_name + record_id).';

-- ============================================================
-- 15. JOURNAL D'AUDIT
-- ============================================================

CREATE TABLE audit_logs (
    id              BIGSERIAL           PRIMARY KEY,
    uuid            UUID                NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    -- Contexte
    company_id      INTEGER             REFERENCES companies(id) ON DELETE SET NULL,
    user_id         INTEGER             REFERENCES users(id) ON DELETE SET NULL,
    -- Action
    action          audit_action        NOT NULL,
    model_name      VARCHAR(128),                           -- "Invoice", "User", "Company"…
    record_id       INTEGER,                                -- ID de l'enregistrement concerné
    record_uuid     UUID,
    -- Données avant/après
    old_values      JSONB,                                  -- État avant modification
    new_values      JSONB,                                  -- État après modification
    changed_fields  TEXT[],                                 -- Liste des champs modifiés
    -- Contexte réseau
    ip_address      INET,
    user_agent      TEXT,
    request_id      VARCHAR(64),                            -- ID de traçabilité de la requête
    -- Métadonnées
    notes           TEXT,                                   -- Commentaire libre
    timestamp       TIMESTAMPTZ         NOT NULL DEFAULT NOW()
    -- Pas de updated_at : les logs d'audit sont IMMUABLES
);

COMMENT ON TABLE audit_logs IS 'Journal d''audit immuable. Rétention 5 ans (conformité fiscale camerounaise). Aucun UPDATE/DELETE autorisé.';

-- Interdire toute modification des logs d'audit via trigger
CREATE OR REPLACE FUNCTION audit_logs_immutable()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'Les journaux d''audit sont immuables et ne peuvent être modifiés.';
END;
$$;

CREATE TRIGGER trg_audit_logs_no_update
    BEFORE UPDATE ON audit_logs
    FOR EACH ROW EXECUTE FUNCTION audit_logs_immutable();

CREATE TRIGGER trg_audit_logs_no_delete
    BEFORE DELETE ON audit_logs
    FOR EACH ROW EXECUTE FUNCTION audit_logs_immutable();

-- ============================================================
-- 16. PARAMÈTRES SYSTÈME PAR SOCIÉTÉ
-- ============================================================

CREATE TABLE system_settings (
    id              SERIAL          PRIMARY KEY,
    company_id      INTEGER         NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    -- Clé-valeur pour la configuration
    key             VARCHAR(128)    NOT NULL,               -- Ex: "sales.invoice.sequence_id"
    value           JSONB           NOT NULL DEFAULT '""',  -- Valeur JSON (string, number, bool, objet)
    description     TEXT,
    module          VARCHAR(64),                            -- Module propriétaire du paramètre
    is_encrypted    BOOLEAN         NOT NULL DEFAULT FALSE, -- Valeur chiffrée AES-256 si TRUE
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_by      INTEGER         REFERENCES users(id) ON DELETE SET NULL,
    CONSTRAINT settings_key_company_unique UNIQUE (company_id, key)
);

COMMENT ON TABLE system_settings IS 'Paramètres de configuration par société (clé-valeur JSON). Couvre tous les modules.';

-- ============================================================
-- 17. INDEX & CONTRAINTES FINAUX
-- ============================================================

-- currencies
CREATE UNIQUE INDEX idx_currencies_base ON currencies(is_base) WHERE is_base = TRUE;

-- languages
CREATE UNIQUE INDEX idx_languages_default ON languages(is_default) WHERE is_default = TRUE;

-- companies
CREATE INDEX idx_companies_niu        ON companies(niu) WHERE niu IS NOT NULL;
CREATE INDEX idx_companies_parent     ON companies(parent_id) WHERE parent_id IS NOT NULL;
CREATE INDEX idx_companies_active     ON companies(active);

-- fiscal_years
CREATE INDEX idx_fiscal_years_company ON fiscal_years(company_id);
CREATE INDEX idx_fiscal_years_status  ON fiscal_years(company_id, status);
CREATE UNIQUE INDEX idx_fiscal_years_default ON fiscal_years(company_id) WHERE is_default = TRUE AND status = 'open';

-- users
CREATE INDEX idx_users_email        ON users(email);
CREATE INDEX idx_users_company      ON users(company_id);
CREATE INDEX idx_users_active       ON users(active) WHERE active = TRUE;
CREATE INDEX idx_users_deleted      ON users(deleted_at) WHERE deleted_at IS NULL;

-- roles
CREATE INDEX idx_roles_company      ON roles(company_id);
CREATE INDEX idx_roles_system       ON roles(is_system);
CREATE UNIQUE INDEX idx_roles_global_name_unique
    ON roles(name)
    WHERE company_id IS NULL;

-- permissions
CREATE INDEX idx_permissions_module ON permissions(module);
CREATE INDEX idx_permissions_code   ON permissions(code);

-- user_roles
CREATE INDEX idx_user_roles_user    ON user_roles(user_id);
CREATE INDEX idx_user_roles_role    ON user_roles(role_id);
CREATE INDEX idx_user_roles_company ON user_roles(company_id);

-- user_companies
CREATE INDEX idx_user_companies_user    ON user_companies(user_id);
CREATE INDEX idx_user_companies_company ON user_companies(company_id);
CREATE UNIQUE INDEX idx_user_companies_default_per_user
    ON user_companies(user_id)
    WHERE is_default = TRUE;

-- refresh_tokens
CREATE INDEX idx_refresh_tokens_user    ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_tokens_hash    ON refresh_tokens(token_hash);
CREATE INDEX idx_refresh_tokens_expiry  ON refresh_tokens(expires_at) WHERE revoked = FALSE;

-- sequences
CREATE INDEX idx_sequences_company  ON sequences(company_id);
CREATE INDEX idx_sequences_code     ON sequences(company_id, code);

-- taxes
CREATE INDEX idx_taxes_company      ON taxes(company_id);
CREATE INDEX idx_taxes_type         ON taxes(company_id, tax_type);
CREATE INDEX idx_taxes_active       ON taxes(company_id, active);

-- notifications
CREATE INDEX idx_notifications_user     ON notifications(user_id) WHERE user_id IS NOT NULL;
CREATE INDEX idx_notifications_company  ON notifications(company_id);
CREATE INDEX idx_notifications_unread   ON notifications(user_id, is_read) WHERE is_read = FALSE;
CREATE INDEX idx_notifications_model    ON notifications(model_name, record_id) WHERE model_name IS NOT NULL;

-- file_attachments
CREATE INDEX idx_files_model        ON file_attachments(model_name, record_id);
CREATE INDEX idx_files_company      ON file_attachments(company_id);
CREATE INDEX idx_files_active       ON file_attachments(active) WHERE active = TRUE;

-- audit_logs
CREATE INDEX idx_audit_company      ON audit_logs(company_id);
CREATE INDEX idx_audit_user         ON audit_logs(user_id);
CREATE INDEX idx_audit_model        ON audit_logs(model_name, record_id);
CREATE INDEX idx_audit_action       ON audit_logs(action);
CREATE INDEX idx_audit_timestamp    ON audit_logs(timestamp DESC);
CREATE INDEX idx_audit_request      ON audit_logs(request_id) WHERE request_id IS NOT NULL;

-- system_settings
CREATE INDEX idx_settings_company   ON system_settings(company_id);
CREATE INDEX idx_settings_module    ON system_settings(module) WHERE module IS NOT NULL;

-- record_rules
CREATE INDEX idx_record_rules_model ON record_rules(model_name);
CREATE INDEX idx_record_rules_role  ON record_rules(role_id);

-- installed_modules
CREATE INDEX idx_modules_status     ON installed_modules(status);
CREATE INDEX idx_modules_name       ON installed_modules(technical_name);

-- ============================================================
-- 18. FONCTION UTILITAIRE : timestamp auto-updated
-- ============================================================

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

-- Application du trigger sur toutes les tables concernées
DO $$
DECLARE
    tbl TEXT;
BEGIN
    FOREACH tbl IN ARRAY ARRAY[
        'currencies','languages','companies','fiscal_years','users',
        'roles','record_rules','sequences','taxes','system_settings'
    ] LOOP
        IF NOT EXISTS (
            SELECT 1
            FROM pg_trigger t
            JOIN pg_class c ON c.oid = t.tgrelid
            JOIN pg_namespace n ON n.oid = c.relnamespace
            WHERE t.tgname = format('trg_%s_updated_at', tbl)
              AND n.nspname = 'public'
              AND c.relname = tbl
        ) THEN
            EXECUTE format(
                'CREATE TRIGGER trg_%I_updated_at
                 BEFORE UPDATE ON %I
                 FOR EACH ROW EXECUTE FUNCTION update_updated_at()',
                tbl, tbl
            );
        END IF;
    END LOOP;
END;
$$;

-- ============================================================
-- 19. DONNÉES D'AMORÇAGE (SEED)
-- ============================================================

-- 19.1 Devise de base : Franc CFA (XAF)
INSERT INTO currencies (name, symbol, iso_code, decimal_places, rounding, is_base, rate)
VALUES
    ('Franc CFA (CEMAC)',   'FCFA', 'XAF', 0, 1,        TRUE,  1.000000),
    ('Euro',                '€',    'EUR', 2, 0.01,     FALSE, 655.957000),
    ('Dollar américain',    '$',    'USD', 2, 0.01,     FALSE, 610.000000);

-- 19.2 Langues supportées
INSERT INTO languages (name, code, iso_code, date_format, time_format, is_default)
VALUES
    ('Français (Cameroun)', 'fr_CM', 'fr', 'dd/MM/yyyy', 'HH:mm:ss', TRUE),
    ('English (Cameroon)',  'en_CM', 'en', 'MM/dd/yyyy', 'hh:mm:ss', FALSE);

-- 19.3 Société par défaut (remplie à l'installation via l'assistant)
INSERT INTO companies (
    name, company_type, country_code, fiscal_regime,
    currency_id, language_id, timezone
)
VALUES (
    'Ma Société',
    'sarl',
    'CM',
    'reel_normal',
    (SELECT id FROM currencies WHERE iso_code = 'XAF'),
    (SELECT id FROM languages  WHERE code    = 'fr_CM'),
    'Africa/Douala'
);

-- 19.4 Exercice fiscal initial 2026
INSERT INTO fiscal_years (company_id, name, code, date_start, date_end, status, is_default)
VALUES (
    (SELECT id FROM companies WHERE name = 'Ma Société'),
    'Exercice 2026', 'FY2026', '2026-01-01', '2026-12-31', 'open', TRUE
);

-- 19.5 Super-administrateur système (mot de passe à changer au 1er login)
INSERT INTO users (
    first_name, last_name, email, password_hash, user_type,
    company_id, is_verified, must_change_password
)
VALUES (
    'Admin', 'SolixERP',
    'admin@solixerp.local',
    -- bcrypt hash généré à l'installation (cost=12) — à changer au 1er login
    crypt('SolixERP@2026!', gen_salt('bf', 12)),
    'super_admin',
    (SELECT id FROM companies WHERE name = 'Ma Société'),
    TRUE,
    TRUE
);

-- 19.6 Accès multi-société pour l'admin
INSERT INTO user_companies (user_id, company_id, is_default)
VALUES (
    (SELECT id FROM users WHERE email = 'admin@solixerp.local'),
    (SELECT id FROM companies WHERE name = 'Ma Société'),
    TRUE
);

-- 19.7 Rôles système pré-définis
INSERT INTO roles (company_id, name, display_name, description, is_system) VALUES
    (NULL, 'super_admin',       'Super Administrateur',     'Accès total à toutes les sociétés et fonctions système',  TRUE),
    (NULL, 'admin',             'Administrateur Société',   'Administration complète d''une société',                  TRUE),
    (NULL, 'accountant',        'Comptable',                'Comptabilité CRUD, lecture Ventes/Achats, DSF',           TRUE),
    (NULL, 'sales_manager',     'Responsable Commercial',   'CRM + Ventes CRUD, reporting commercial',                 TRUE),
    (NULL, 'sales_rep',         'Commercial',               'CRM + Ventes sur ses propres dossiers',                   TRUE),
    (NULL, 'purchase_manager',  'Responsable Achats',       'Achats CRUD, Stock lecture, Fournisseurs',                TRUE),
    (NULL, 'warehouse_manager', 'Responsable Logistique',   'Stock CRUD, Ventes/Achats lecture',                       TRUE),
    (NULL, 'hr_manager',        'Responsable RH',           'RH CRUD, Paie, CNPS',                                     TRUE),
    (NULL, 'project_manager',   'Chef de Projet',           'Projets CRUD, Feuilles de temps',                         TRUE),
    (NULL, 'employee',          'Employé',                  'Self-service : congés, profil, feuilles de temps',        TRUE),
    (NULL, 'auditor',           'Auditeur',                 'Lecture seule sur tous les modules',                      TRUE);

-- 19.8 Attribution du rôle super_admin à l'utilisateur admin
INSERT INTO user_roles (user_id, role_id, company_id)
VALUES (
    (SELECT id FROM users WHERE email = 'admin@solixerp.local'),
    (SELECT id FROM roles WHERE name = 'super_admin' AND company_id IS NULL),
    (SELECT id FROM companies WHERE name = 'Ma Société')
);

-- 19.9 Permissions Core (socle — les modules ajouteront les leurs via leurs migrations)
INSERT INTO permissions (code, module, resource, action, description) VALUES
    -- Core : Users
    ('core.user.create',        'core', 'user',     'create',       'Créer un utilisateur'),
    ('core.user.read',          'core', 'user',     'read',         'Voir les utilisateurs'),
    ('core.user.update',        'core', 'user',     'update',       'Modifier un utilisateur'),
    ('core.user.delete',        'core', 'user',     'delete',       'Supprimer un utilisateur'),
    -- Core : Rôles
    ('core.role.create',        'core', 'role',     'create',       'Créer un rôle'),
    ('core.role.read',          'core', 'role',     'read',         'Voir les rôles'),
    ('core.role.update',        'core', 'role',     'update',       'Modifier un rôle'),
    ('core.role.delete',        'core', 'role',     'delete',       'Supprimer un rôle'),
    ('core.role.assign',        'core', 'role',     'assign',       'Affecter un rôle à un utilisateur'),
    -- Core : Sociétés
    ('core.company.create',     'core', 'company',  'create',       'Créer une société'),
    ('core.company.read',       'core', 'company',  'read',         'Voir les sociétés'),
    ('core.company.update',     'core', 'company',  'update',       'Modifier une société'),
    ('core.company.delete',     'core', 'company',  'delete',       'Supprimer une société'),
    -- Core : Modules
    ('core.module.install',     'core', 'module',   'install',      'Installer un module'),
    ('core.module.uninstall',   'core', 'module',   'uninstall',    'Désinstaller un module'),
    -- Core : Paramètres
    ('core.settings.read',      'core', 'settings', 'read',         'Voir les paramètres système'),
    ('core.settings.update',    'core', 'settings', 'update',       'Modifier les paramètres système'),
    -- Core : Audit
    ('core.audit.read',         'core', 'audit',    'read',         'Consulter le journal d''audit'),
    -- Core : Taxes
    ('core.tax.create',         'core', 'tax',      'create',       'Créer une taxe'),
    ('core.tax.read',           'core', 'tax',      'read',         'Voir les taxes'),
    ('core.tax.update',         'core', 'tax',      'update',       'Modifier une taxe'),
    ('core.tax.delete',         'core', 'tax',      'delete',       'Supprimer une taxe'),
    -- Core : Fichiers
    ('core.file.upload',        'core', 'file',     'upload',       'Uploader des fichiers'),
    ('core.file.read',          'core', 'file',     'read',         'Télécharger des fichiers'),
    ('core.file.delete',        'core', 'file',     'delete',       'Supprimer des fichiers');

-- 19.10 Taxes camerounaises par défaut
INSERT INTO taxes (company_id, name, description, tax_type, computation, scope, amount, is_cameroon_tva, fiscal_code)
VALUES (
    (SELECT id FROM companies WHERE name = 'Ma Société'),
    'TVA 17,5 %', 'Taxe sur la Valeur Ajoutée — taux normal camerounais',
    'tva', 'percent', 'all', 17.5, TRUE, 'TVA_175'
);

INSERT INTO taxes (company_id, name, description, tax_type, computation, scope, amount, parent_tax_id, is_cameroon_cac, fiscal_code)
VALUES (
    (SELECT id FROM companies WHERE name = 'Ma Société'),
    'CAC 10 %', 'Centimes Additionnels Communaux — 10 % sur le montant TVA',
    'cac', 'percent_of_tax', 'all', 10.0,
    (SELECT id FROM taxes WHERE fiscal_code = 'TVA_175'),
    TRUE, 'CAC_10'
);

INSERT INTO taxes (company_id, name, description, tax_type, computation, scope, amount, fiscal_code)
VALUES
    (
        (SELECT id FROM companies WHERE name = 'Ma Société'),
        'TVA 0 % (Export/ZFI)',
        'TVA taux zéro — exportations et Zone Franche Industrielle',
        'tva', 'percent', 'sale', 0.0, 'TVA_0'
    ),
    (
        (SELECT id FROM companies WHERE name = 'Ma Société'),
        'TVA Exonérée',
        'Opérations exonérées de TVA selon le CGI camerounais',
        'tva', 'percent', 'all', 0.0, 'TVA_EXO'
    ),
    (
        (SELECT id FROM companies WHERE name = 'Ma Société'),
        'Retenue à la source 5,5 %',
        'Retenue sur prestataires de services — régime du réel simplifié',
        'retenue', 'percent', 'purchase', 5.5, 'RAS_55'
    ),
    (
        (SELECT id FROM companies WHERE name = 'Ma Société'),
        'Retenue à la source 16,5 %',
        'Retenue sur prestataires de services — régime du réel normal',
        'retenue', 'percent', 'purchase', 16.5, 'RAS_165'
    ),
    (
        (SELECT id FROM companies WHERE name = 'Ma Société'),
        'IS 30 %',
        'Impôt sur les Sociétés — taux normal (33 % CAC compris)',
        'is', 'percent', 'all', 30.0, 'IS_30'
    );

-- 19.11 Séquences de numérotation par défaut
INSERT INTO sequences (company_id, name, code, prefix, padding, include_year, reset_frequency)
VALUES
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'Numérotation des devis',               'QUOTE',    'DEV',  5, TRUE,  'year'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'Numérotation des commandes client',    'SALE_ORDER','BC',  5, TRUE,  'year'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'Numérotation des factures client',     'INVOICE',  'FAC',  5, TRUE,  'year'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'Numérotation des avoirs',              'CREDIT',   'AVO',  5, TRUE,  'year'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'Numérotation des paiements',           'PAYMENT',  'PAY',  5, TRUE,  'year'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'Numérotation des bons de commande',    'PO',       'BCA',  5, TRUE,  'year'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'Numérotation des factures fournisseur','BILL',     'FRS',  5, TRUE,  'year'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'Numérotation des transferts de stock', 'TRANSFER', 'TRF',  5, TRUE,  'year'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'Numérotation des bulletins de paie',   'PAYSLIP',  'BUL',  5, TRUE,  'month'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'Numérotation des projets',             'PROJECT',  'PRJ',  4, TRUE,  'never');

-- 19.12 Module Core enregistré
INSERT INTO installed_modules (technical_name, display_name, version, category, summary, author, status, installable, auto_install, installed_at)
VALUES (
    'core',
    'Noyau SolixERP',
    '1.0.0',
    'Core',
    'Socle technique et fonctionnel partagé par tous les modules — auth, RBAC, multi-société, configuration.',
    'SolixERP Team',
    'installed',
    FALSE,
    TRUE,
    NOW()
);

-- 19.13 Paramètres système par défaut
INSERT INTO system_settings (company_id, key, value, description, module) VALUES
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.currency.base',               '"XAF"',        'Code ISO de la devise de base',                    'core'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.timezone',                    '"Africa/Douala"','Fuseau horaire de la société',                   'core'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.language.default',            '"fr_CM"',      'Langue par défaut de la société',                  'core'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.date_format',                 '"dd/MM/yyyy"', 'Format de date affiché dans l''interface',          'core'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.security.max_login_attempts', '5',            'Nombre de tentatives avant verrouillage',           'core'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.security.lockout_minutes',    '30',           'Durée de verrouillage du compte en minutes',        'core'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.security.jwt_expiry_hours',   '8',            'Durée de vie du JWT access token en heures',        'core'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.security.mfa_required',       'false',        'MFA obligatoire pour tous les utilisateurs',        'core'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.vat.rate',                    '17.5',         'Taux TVA normal camerounais (%)',                   'core'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.cac.rate',                    '10.0',         'Taux CAC sur TVA (%)',                              'core'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.is.rate',                     '30.0',         'Taux IS (Impôt sur Sociétés) (%)',                  'core'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.file.max_size_mb',            '25',           'Taille maximale d''un fichier uploadé (Mo)',         'core'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.audit.retention_years',       '5',            'Durée de rétention des logs d''audit (années)',     'core'),
    ((SELECT id FROM companies WHERE name = 'Ma Société'), 'core.tenant.mode',                 '"single"',     'Mode multi-tenant : single | multi',                'core');

COMMIT;

-- ============================================================
-- VÉRIFICATION FINALE (à exécuter manuellement pour valider)
-- ============================================================
-- SELECT schemaname, tablename, tableowner FROM pg_tables WHERE schemaname = 'public' ORDER BY tablename;
-- SELECT table_name, column_name, data_type FROM information_schema.columns WHERE table_schema = 'public' ORDER BY table_name, ordinal_position;
-- SELECT COUNT(*) FROM currencies;        -- Attendu : 3
-- SELECT COUNT(*) FROM languages;         -- Attendu : 2
-- SELECT COUNT(*) FROM roles;             -- Attendu : 11
-- SELECT COUNT(*) FROM permissions;       -- Attendu : 25
-- SELECT COUNT(*) FROM taxes;             -- Attendu : 7
-- SELECT COUNT(*) FROM sequences;         -- Attendu : 10
-- SELECT COUNT(*) FROM system_settings;   -- Attendu : 14

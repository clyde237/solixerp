# CAHIER DES CHARGES — SolixERP

## Système de Planification des Ressources d'Entreprise Modulaire et Multi-Secteurs

**Version :** 1.0
**Date :** 27 mars 2026
**Classification :** Confidentiel — Usage interne et partenaires autorisés
**Statut :** Document de référence pour développement

---

## TABLE DES MATIÈRES

1. Présentation générale du projet
2. Objectifs du projet
3. Périmètre fonctionnel
4. Description détaillée des modules
5. Architecture technique recommandée
6. Choix technologiques justifiés
7. Modélisation des données et structure du projet
8. Gestion des utilisateurs et sécurité
9. API et communication entre services
10. UX/UI
11. Performance et scalabilité
12. Stratégie de déploiement
13. Maintenance et évolutivité
14. Planning prévisionnel
15. Livrables attendus
16. Risques et contraintes
17. Vision long terme
18. Stratégie de monétisation

---

## 1. PRÉSENTATION GÉNÉRALE DU PROJET

### 1.1 Vision

SolixERP est un progiciel de gestion intégré (ERP) moderne, modulaire et souverain, conçu pour répondre aux besoins spécifiques des entreprises opérant au Cameroun et dans l'espace CEMAC/OHADA. Le projet naît d'un constat clair : les PME au Cameroun ont besoin d'investissements substantiels en infrastructure de conformité, tels que des systèmes comptables et des mécanismes de reporting fiscal, tandis que les régimes fiscaux et réglementaires en constante évolution posent des défis considérables aux petites et moyennes entreprises.

Le marché africain des ERP est en pleine expansion : le marché ERP au Moyen-Orient et en Afrique était évalué à 5,38 milliards USD en 2024 et devrait croître à un TCAC de 8,7 % pour atteindre 10,20 milliards USD d'ici 2032. SolixERP ambitionne de capter une part significative de ce marché en offrant une solution nativement conforme à la réglementation locale.

### 1.2 Positionnement

SolixERP se positionne comme **l'alternative africaine** aux ERP internationaux (Odoo, SAP Business One, ERPNext) en offrant :

- **Conformité native OHADA/SYSCOHADA** : le gouvernement camerounais exige l'utilisation des normes comptables OHADA, utilisées par 14 nations africaines
- **Fiscalité camerounaise intégrée** : TVA à 19,25 % (CAC inclus), IS, IRPP, IGS, DSF automatisée
- **Gestion sociale CNPS native** : calcul automatique des cotisations selon les barèmes en vigueur
- **Fonctionnement optimal en contexte d'infrastructure limitée** : mode hors ligne, faible consommation de bande passante
- **Coût total de possession (TCO) compétitif** adapté au pouvoir d'achat local

### 1.3 Public cible

| Segment | Description | Taille estimée |
|---------|-------------|----------------|
| **PME camerounaises** | Commerce, services, BTP, artisanat (CA 10M–500M FCFA) | ~90 000 entreprises |
| **ETI/Grandes entreprises** | Industrie, import/export, groupes (CA > 500M FCFA) | ~5 000 entreprises |
| **Organisations** | ONG, associations, projets de développement | ~3 000 structures |
| **Expansion CEMAC** | Gabon, Congo, Tchad, RCA, Guinée Équatoriale | Phase 2 |

### 1.4 Secteurs d'activité couverts

- **BTP** : suivi de chantiers, métrés, sous-traitance, décomptes
- **Commerce** : distribution, import/export, point de vente
- **Services** : consulting, maintenance, prestataires IT
- **Industrie** : production, assemblage, gestion des nomenclatures (BOM)
- **Agriculture** : exploitations, coopératives, traçabilité

---

## 2. OBJECTIFS DU PROJET

### 2.1 Objectifs fonctionnels

| # | Objectif | Indicateur de succès |
|---|----------|---------------------|
| OF-01 | Gérer l'intégralité du cycle vente (devis → facture → encaissement) | Temps de génération d'une facture < 30s |
| OF-02 | Automatiser la comptabilité selon le SYSCOHADA révisé | Génération DSF conforme en < 5 clics |
| OF-03 | Calculer automatiquement les cotisations CNPS | Zéro écart avec les barèmes CNPS officiels |
| OF-04 | Gérer les stocks multi-entrepôts avec traçabilité | Écart d'inventaire < 2 % |
| OF-05 | Piloter les projets et tâches avec suivi budgétaire | Visibilité temps réel sur rentabilité projet |
| OF-06 | Produire les déclarations fiscales (TVA, IS, DSF, IGS) | Conformité 100 % avec le CGI camerounais |
| OF-07 | Gérer le cycle RH complet (paie, congés, CNPS) | Génération bulletin de paie conforme en < 1 min |
| OF-08 | Offrir un CRM intégré avec pipeline de ventes | Taux d'adoption utilisateur > 70 % |
| OF-09 | Fournir des tableaux de bord décisionnels | Rafraîchissement données < 5 min |

### 2.2 Objectifs techniques

| # | Objectif | Cible |
|---|----------|-------|
| OT-01 | Architecture modulaire activable/désactivable | Chaque module = unité indépendante |
| OT-02 | API-first pour intégrations tierces | 100 % des fonctionnalités exposées via API |
| OT-03 | Temps de réponse API | P95 < 200ms, P99 < 500ms |
| OT-04 | Disponibilité | 99,5 % (hors maintenance planifiée) |
| OT-05 | Support multi-tenant | Isolation complète des données par tenant |
| OT-06 | Internationalisation (i18n) | Français, Anglais (natifs), extensible |
| OT-07 | Sécurité | OWASP Top 10 couvert, chiffrement AES-256 |

### 2.3 Objectifs business

| # | Objectif | Horizon |
|---|----------|---------|
| OB-01 | Atteindre 100 entreprises clientes | 12 mois post-lancement |
| OB-02 | MRR (Monthly Recurring Revenue) de 15M FCFA | 18 mois |
| OB-03 | Breakeven opérationnel | 24 mois |
| OB-04 | Expansion sur 2 pays CEMAC additionnels | 36 mois |
| OB-05 | Marketplace de modules communautaires | 24 mois |

---

## 3. PÉRIMÈTRE FONCTIONNEL

### 3.1 Périmètre inclus (IN SCOPE) — Phase 1

| Module | Priorité | Description sommaire |
|--------|----------|---------------------|
| **Core (Noyau)** | P0 — Critique | Authentification, RBAC, configuration, multi-société |
| **CRM** | P1 — Haute | Prospects, opportunités, pipeline, activités |
| **Ventes** | P0 — Critique | Devis, commandes, factures, avoirs, encaissements |
| **Achats** | P1 — Haute | Demandes d'achat, bons de commande, réceptions, factures fournisseurs |
| **Stocks** | P1 — Haute | Entrepôts, mouvements, inventaires, valorisation |
| **Comptabilité** | P0 — Critique | Plan comptable OHADA, écritures, grand livre, DSF, TVA, IS |
| **RH & Paie** | P1 — Haute | Employés, contrats, congés, bulletins de paie, CNPS |
| **Projets** | P2 — Moyenne | Projets, tâches, feuilles de temps, budgets |
| **Reporting** | P1 — Haute | Tableaux de bord, rapports standards, exports |

### 3.2 Périmètre exclu (OUT OF SCOPE) — Phase 1

| Fonctionnalité | Justification | Phase envisagée |
|----------------|---------------|-----------------|
| Module Production/MRP | Complexité élevée, nécessite stabilisation du core | Phase 2 |
| Point de Vente (POS) | Matériel spécifique, intégration caisse | Phase 2 |
| E-commerce / Portail client | Nécessite API stabilisée | Phase 2 |
| Module Immobilisations | Dépend du module comptable stabilisé | Phase 2 |
| Gestion de flotte véhicules | Module sectoriel BTP/transport | Phase 3 |
| BI avancée / IA prédictive | Nécessite volume de données suffisant | Phase 3 |
| Mobile natif (iOS/Android) | PWA suffisante en Phase 1, natif en Phase 2 | Phase 2 |
| Multi-devises avancé | Au-delà du FCFA, EUR, USD basiques | Phase 2 |

### 3.3 Hypothèses et pré-requis

- Les utilisateurs disposent d'une connexion Internet (minimum 1 Mbps)
- Le navigateur cible est Chrome/Edge/Firefox (versions récentes)
- L'entreprise cliente dispose d'au moins un utilisateur formé
- La comptabilité suit le SYSCOHADA révisé (entrée en vigueur 2019 au Cameroun)
- La loi de finances 2019 consacre l'entrée en vigueur du nouvel Acte uniforme révisé relatif au droit et au système comptable OHADA au Cameroun, et toute DSF doit désormais être présentée conformément au SYSCOHADA révisé

---

## 4. DESCRIPTION DÉTAILLÉE DES MODULES

### 4.1 Module Core (Noyau)

**Objectif :** Fournir le socle technique et fonctionnel partagé par tous les modules — gestion des utilisateurs, des sociétés, de la configuration globale et de l'inter-module.

**Acteurs :** Administrateur système, Super-administrateur, tous les utilisateurs (indirectement)

**Fonctionnalités clés :**

| Réf | Fonctionnalité | Description |
|-----|---------------|-------------|
| CORE-01 | Multi-société | Gestion de plusieurs entités juridiques dans une même instance |
| CORE-02 | Configuration globale | Devises, langues, formats de date, fuseaux horaires |
| CORE-03 | Gestion des modules | Activation/désactivation de modules, gestion des dépendances |
| CORE-04 | Système de notifications | Notifications in-app, email, webhooks |
| CORE-05 | Moteur de séquences | Numérotation automatique configurable (factures, devis, etc.) |
| CORE-06 | Gestion des fichiers | Upload, stockage, prévisualisation de documents |
| CORE-07 | Système d'audit | Journalisation de toutes les actions critiques |
| CORE-08 | Paramètres fiscaux | Configuration TVA, IS, CAC selon la réglementation camerounaise |

**Règles métier :**
- Chaque société possède son propre plan comptable et ses paramètres fiscaux
- Le taux général de TVA au Cameroun est de 17,5 % (19,25 % avec les centimes additionnels communaux)
- Le résultat fiscal est imposé au taux unique de 30 % (33 % CAC compris), avec un taux réduit selon la LF 2021
- Les séquences de numérotation doivent être uniques, non modifiables et sans rupture

---

### 4.2 Module CRM (Gestion de la Relation Client)

**Objectif :** Centraliser la gestion des prospects, contacts et opportunités commerciales pour améliorer le taux de conversion et la fidélisation.

**Acteurs :** Commercial, Directeur commercial, Marketing

**Fonctionnalités clés :**

| Réf | Fonctionnalité | Description |
|-----|---------------|-------------|
| CRM-01 | Gestion des contacts | Fiches contacts/entreprises avec coordonnées, historique, tags |
| CRM-02 | Pipeline de ventes | Visualisation Kanban des opportunités par étape |
| CRM-03 | Gestion des activités | Appels, rendez-vous, emails, tâches planifiées |
| CRM-04 | Scoring des leads | Notation automatique selon critères configurables |
| CRM-05 | Conversion lead → client | Transformation en client + création de devis |
| CRM-06 | Rapports CRM | Taux de conversion, CA prévisionnel, performance commerciale |
| CRM-07 | Import/Export contacts | CSV, Excel avec dédoublonnage automatique |

**Règles métier :**
- Un prospect ne peut être converti en client que s'il possède au minimum : nom, téléphone ou email, et ville
- L'historique des interactions est conservé indéfiniment et non supprimable
- Chaque opportunité doit être rattachée à un commercial responsable
- Le pipeline est configurable (étapes, probabilités de succès)

**Cas d'usage concret :**
> *Société CamBuild (BTP à Douala) :* Le commercial Monsieur NKENG reçoit un appel d'un promoteur immobilier intéressé par des travaux de fondation. Il crée un lead dans SolixERP, programme un rendez-vous sur site via l'activité « Visite terrain ». Après le rendez-vous, il fait passer le lead à l'étape « Qualification » et génère un devis directement depuis la fiche opportunité. Le directeur commercial suit le pipeline global et identifie que 3 opportunités BTP d'un montant total de 45M FCFA sont en phase « Négociation ».*

---

### 4.3 Module Ventes

**Objectif :** Gérer l'intégralité du cycle de vente, du devis à l'encaissement, en conformité avec la réglementation fiscale camerounaise.

**Acteurs :** Commercial, Responsable des ventes, Comptable, Client (portail futur)

**Fonctionnalités clés :**

| Réf | Fonctionnalité | Description |
|-----|---------------|-------------|
| VTE-01 | Création de devis | Devis multi-lignes avec produits/services, remises, taxes |
| VTE-02 | Conversion devis → commande | Transformation en un clic avec traçabilité |
| VTE-03 | Gestion des bons de commande | Validation, suivi, modification contrôlée |
| VTE-04 | Facturation | Factures simples, partielles, d'acompte, d'avoir |
| VTE-05 | Calcul TVA automatique | Application du taux 19,25 % (TVA 17,5 % + CAC 10 %) |
| VTE-06 | Gestion des encaissements | Paiements multiples, partiels, avances |
| VTE-07 | Bons de livraison | Génération liée aux commandes, signature électronique |
| VTE-08 | Liste de prix | Tarifs par client, par catégorie, par volume |
| VTE-09 | Conditions de paiement | Net 30, Net 60, échéanciers personnalisés |
| VTE-10 | Retenues à la source | Calcul automatique des retenues (5,5 %, 16,5 %, etc.) |

**Règles métier :**
- Toute facture validée est **immuable** — seuls les avoirs permettent d'annuler
- La numérotation des factures est séquentielle, sans rupture, par exercice fiscal
- Un taux zéro (0 %) de TVA s'applique aux exportations des produits imposables et à toutes les opérations réalisées avec les entreprises situées dans la zone franche industrielle
- Les factures doivent mentionner obligatoirement : NIU du vendeur, NIU de l'acheteur (si régime du réel), montant HT, TVA, TTC
- Les centimes additionnels communaux sont une taxe supplémentaire de 10 % qui frappe la TVA — le système doit calculer TVA + CAC automatiquement

**Cas d'usage concret :**
> *Entreprise ElectroPro (commerce d'électronique à Yaoundé) :* Le commercial crée un devis pour un lot de 50 onduleurs à 85 000 FCFA/unité HT. Le système calcule automatiquement : sous-total HT = 4 250 000 FCFA, TVA 17,5 % = 743 750 FCFA, CAC 10 % sur TVA = 74 375 FCFA, TTC = 5 068 125 FCFA. Le client accepte, le devis est converti en commande, puis en facture partielle de 50 % à la confirmation, et 50 % à la livraison.*

---

### 4.4 Module Achats

**Objectif :** Gérer le cycle complet d'approvisionnement, de la demande interne au paiement fournisseur, avec contrôle budgétaire.

**Acteurs :** Acheteur, Demandeur interne, Responsable achats, Comptable

**Fonctionnalités clés :**

| Réf | Fonctionnalité | Description |
|-----|---------------|-------------|
| ACH-01 | Demande d'achat | Soumission par tout employé, workflow de validation |
| ACH-02 | Appel d'offres | Envoi à plusieurs fournisseurs, comparaison |
| ACH-03 | Bon de commande | Génération, validation hiérarchique, envoi fournisseur |
| ACH-04 | Réception marchandises | Contrôle quantitatif/qualitatif, écarts |
| ACH-05 | Rapprochement 3 voies | BC ↔ Réception ↔ Facture fournisseur |
| ACH-06 | Gestion des fournisseurs | Fiches, évaluation, historique, conditions |
| ACH-07 | Factures fournisseurs | Saisie, validation, préparation paiement |
| ACH-08 | Budget d'achat | Enveloppes par service, alertes de dépassement |

**Règles métier :**
- Toute commande supérieure à un seuil configurable (ex. 500 000 FCFA) nécessite une validation hiérarchique
- Le rapprochement 3 voies tolère un écart configurable (défaut : 2 % ou 5 000 FCFA)
- Les fournisseurs assujettis au réel doivent avoir un NIU renseigné
- Les retenues à la source sur prestataires sont calculées automatiquement

---

### 4.5 Module Gestion des Stocks

**Objectif :** Assurer la traçabilité complète des mouvements de marchandises, optimiser les niveaux de stock et supporter la valorisation comptable.

**Acteurs :** Magasinier, Responsable logistique, Acheteur, Comptable

**Fonctionnalités clés :**

| Réf | Fonctionnalité | Description |
|-----|---------------|-------------|
| STK-01 | Gestion multi-entrepôts | Entrepôts, zones, emplacements |
| STK-02 | Mouvements de stock | Entrées, sorties, transferts inter-entrepôts |
| STK-03 | Inventaires | Inventaire physique complet ou tournant |
| STK-04 | Méthodes de valorisation | CUMP, FIFO, LIFO (CUMP par défaut OHADA) |
| STK-05 | Niveaux de réapprovisionnement | Stock min, stock max, point de commande |
| STK-06 | Numéros de lot / Série | Traçabilité par lot ou par numéro de série |
| STK-07 | Gestion des produits | Catégories, variantes, unités de mesure |
| STK-08 | Rapports de stock | État des stocks, mouvements, valorisation |

**Règles métier :**
- La méthode CUMP (Coût Unitaire Moyen Pondéré) est la méthode par défaut, conformément au SYSCOHADA
- Tout mouvement de stock génère automatiquement une écriture comptable si le module comptabilité est activé
- Un article dont le stock atteint le point de commande déclenche une alerte et peut auto-générer une demande d'achat
- Les ajustements d'inventaire nécessitent une justification et un validateur

---

### 4.6 Module Comptabilité

**Objectif :** Gérer la comptabilité générale, auxiliaire et analytique en conformité totale avec le SYSCOHADA révisé et la fiscalité camerounaise, incluant la production automatisée de la DSF.

**Acteurs :** Comptable, Chef comptable, Expert-comptable, Directeur financier, Administration fiscale (indirectement)

**Fonctionnalités clés :**

| Réf | Fonctionnalité | Description |
|-----|---------------|-------------|
| CPT-01 | Plan comptable OHADA | Plan comptable SYSCOHADA révisé pré-configuré, personnalisable |
| CPT-02 | Journaux comptables | Achats, ventes, banque, OD, caisse, etc. |
| CPT-03 | Écritures comptables | Saisie manuelle et automatique (depuis ventes/achats/paie) |
| CPT-04 | Grand livre & Balance | Par compte, par période, par auxiliaire |
| CPT-05 | Lettrage | Rapprochement créances/dettes, automatique et manuel |
| CPT-06 | Rapprochement bancaire | Import relevés (CSV/OFX), rapprochement semi-automatique |
| CPT-07 | Déclarations TVA | Calcul TVA collectée, déductible, TVA due, état préformaté |
| CPT-08 | DSF automatisée | Génération des tableaux DSF conformes au format DGI |
| CPT-09 | Calcul IS/IRPP | Détermination du résultat fiscal, réintégrations/déductions |
| CPT-10 | États financiers OHADA | Bilan, compte de résultat, TAFIRE, annexes |
| CPT-11 | Comptabilité analytique | Axes analytiques multiples (projet, département, activité) |
| CPT-12 | Gestion exercices | Ouverture, clôture, reports à nouveau |
| CPT-13 | Acomptes IS | Calcul de l'acompte mensuel de 2,2 % du CA |
| CPT-14 | Centimes additionnels communaux | Calcul automatique des CAC sur TVA, IS, IRPP |

**Règles métier :**

La comptabilité de SolixERP doit impérativement respecter les spécificités camerounaises :

1. **Plan comptable SYSCOHADA révisé** : ce régime implique la détermination du bénéfice imposable à partir d'une comptabilité tenue selon les normes OHADA

2. **Régimes d'imposition** : Le système doit supporter les différents régimes :
   - Impôt Général Synthétique (IGS) : applicable aux personnes dont le CA annuel est strictement inférieur à 50 millions de FCFA
   - Régime du Réel : concerne obligatoirement les entreprises dont le CA HT est égal ou supérieur à 50 millions de FCFA

3. **TVA** : Taux de 17,5 % + CAC de 10 % (soit 19,25 % effectif), taux zéro pour les exportations

4. **IS** : La Loi des Finances de 2021 a réduit ce taux à 28 % (30,8 % CAC compris) pour les entreprises réalisant un CA inférieur à 3 milliards

5. **DSF** : La DSF doit être réalisée conformément au système comptable OHADA et doit être déposée au plus tard le 15 mars de l'exercice suivant

6. **Acompte IS** : Un acompte représentant 2,2 % (CAC compris) du chiffre d'affaires réalisé au cours de chaque mois est payé au plus tard le 15 du mois suivant

7. **Certification** : La Loi de Finances pour 2025 prévoit une obligation d'annexer à la DSF une attestation de certification des états financiers délivrée par le commissaire aux comptes

8. **Télédéclaration** : Depuis 2021, toutes les entreprises doivent effectuer le dépôt de la DSF en ligne via le portail impots.cm

**Cas d'usage concret :**
> *Cabinet d'architecture ArchiDesign SARL (CA 120M FCFA, régime du réel) :* Le comptable saisit les factures de vente et d'achat qui génèrent automatiquement les écritures comptables. À la fin du mois de février, il lance la préparation de la DSF via SolixERP. Le système génère automatiquement les tableaux réglementaires (bilan, compte de résultat, TAFIRE, notes annexes) au format conforme à la DGI. Le fichier est exporté pour télédéclaration sur impots.cm avant le 15 mars. L'acompte IS de 2,2 % sur le CA mensuel est calculé automatiquement chaque mois.*

---

### 4.7 Module Ressources Humaines & Paie

**Objectif :** Gérer le cycle de vie complet des employés, la paie conforme au droit du travail camerounais et les déclarations sociales CNPS.

**Acteurs :** Responsable RH, Manager, Employé (self-service), Comptable paie

**Fonctionnalités clés :**

| Réf | Fonctionnalité | Description |
|-----|---------------|-------------|
| RH-01 | Fiches employés | Informations personnelles, contrat, poste, catégorie |
| RH-02 | Gestion des contrats | CDD, CDI, stages, renouvellements, avenants |
| RH-03 | Gestion des congés | Demande, validation, solde, planification |
| RH-04 | Gestion des absences | Maladie, maternité, permissions exceptionnelles |
| RH-05 | Bulletins de paie | Calcul automatique brut → net, retenues, cotisations |
| RH-06 | Cotisations CNPS | Calcul Pension vieillesse, Allocations familiales, Risques pro |
| RH-07 | IRPP sur salaires | Calcul de l'impôt sur le revenu avec barème progressif |
| RH-08 | Organigramme | Visualisation hiérarchique de l'entreprise |
| RH-09 | Évaluations | Évaluation périodique des performances |
| RH-10 | Déclarations sociales | DIPE (Déclaration Individuelle des Salaires du Personnel Employé) |
| RH-11 | Registre d'employeur | Registre légal obligatoire |
| RH-12 | Certificats de travail | Génération automatique conforme |

**Règles métier — Congés :**
- Le travailleur acquiert droit au congé payé, à la charge de son employeur, à raison d'un jour et demi ouvrable par mois de service effectif
- Soit 18 jours ouvrables par an, cette durée est augmentée en tenant compte de l'ancienneté du travailleur dans l'entreprise, en faveur des mères salariées et des jeunes travailleurs de moins de 18 ans
- Pour les employés ayant plus de 5 ans d'ancienneté, le droit augmente de 2 jours ouvrables par année de service au-delà de la cinquième année
- La semaine légale de travail standard est généralement de 40 heures pour la plupart des secteurs

**Règles métier — Cotisations CNPS :**
- La seule charge sociale CNPS à supporter par le travailleur est la « Pension vieillesse » au taux de 4,2 % de la base cotisable sans excéder le plafond mensuel de 750 000 FCFA
- L'employeur supporte trois charges sociales CNPS : Pension vieillesse au taux de 4,2 %, Allocations familiales au taux de 7 %, et les risques professionnels
- Les risques professionnels sont payés par l'employeur en fonction du groupe de risque : Groupe A (risque faible) 1,75 %, Groupe B (risque moyen) 2,50 %, Groupe C (risque élevé) 5,00 %
- Les charges sociales CNPS retenues à la paie du mois en cours doivent être payées avant le 15 du mois suivant
- Toute entreprise ayant des employés a l'obligation de les affilier à la CNPS dans les 8 jours qui suivent leur embauche

**Structure du bulletin de paie :**

```
┌─────────────────────────────────────────────────┐
│              BULLETIN DE PAIE                     │
│  Société : [Nom]  NIU : [xxx]  CNPS : [xxx]     │
├─────────────────────────────────────────────────┤
│ SALAIRE DE BASE                    xxx xxx FCFA  │
│ + Sursalaire                       xxx xxx FCFA  │
│ + Heures supplémentaires           xxx xxx FCFA  │
│ + Primes (rendement, ancienneté)   xxx xxx FCFA  │
│ + Indemnités (transport, logement) xxx xxx FCFA  │
│ = SALAIRE BRUT                     xxx xxx FCFA  │
├─────────────────────────────────────────────────┤
│ RETENUES SALARIALES                              │
│ - CNPS Pension Vieillesse (4,2%)   xxx xxx FCFA  │
│ - IRPP (barème progressif)         xxx xxx FCFA  │
│ - CAC sur IRPP (10%)               xxx xxx FCFA  │
│ - Cotisation syndicale (si appl.)  xxx xxx FCFA  │
│ = TOTAL RETENUES                   xxx xxx FCFA  │
├─────────────────────────────────────────────────┤
│ = NET À PAYER                      xxx xxx FCFA  │
├─────────────────────────────────────────────────┤
│ CHARGES PATRONALES                               │
│   CNPS PV (4,2%) + AF (7%) + RP (x%)            │
└─────────────────────────────────────────────────┘
```

**Cas d'usage concret :**
> *Entreprise TransCam (transport, 45 employés, Groupe C pour les risques professionnels) :* Le responsable RH lance la paie mensuelle. SolixERP calcule automatiquement pour chaque employé : salaire brut, CNPS salariale (4,2 % plafonnée à 750 000 FCFA), IRPP selon le barème progressif, CAC. Le chauffeur MBARGA (salaire brut 180 000 FCFA, 8 ans d'ancienneté) a une pension vieillesse salariale de 7 560 FCFA. La part patronale s'élève à : PV 7 560 FCFA + AF 12 600 FCFA + RP 9 000 FCFA (5 % groupe C). La déclaration CNPS est pré-remplie pour télédéclaration avant le 15 du mois suivant.*

---

### 4.8 Module Projets & Tâches

**Objectif :** Planifier, suivre et piloter les projets avec gestion budgétaire intégrée, feuilles de temps et affectation de ressources.

**Acteurs :** Chef de projet, Membre d'équipe, Direction

**Fonctionnalités clés :**

| Réf | Fonctionnalité | Description |
|-----|---------------|-------------|
| PRJ-01 | Création de projets | Nom, client, budget, dates, responsable |
| PRJ-02 | Gestion des tâches | Création, affectation, priorité, dépendances |
| PRJ-03 | Kanban & Gantt | Visualisation Kanban et diagramme de Gantt |
| PRJ-04 | Feuilles de temps | Saisie des heures par tâche, validation |
| PRJ-05 | Suivi budgétaire | Budget prévisionnel vs. réalisé (coûts, revenus) |
| PRJ-06 | Jalons | Points de contrôle avec dates cibles |
| PRJ-07 | Documents projet | Attachement de fichiers et documents |
| PRJ-08 | Rapports projet | Rentabilité, avancement, charge par ressource |

**Règles métier :**
- Un projet peut être lié à un client et à des lignes de facturation (facturation au temps passé)
- Les feuilles de temps alimentent automatiquement le module de paie (heures supplémentaires)
- Le budget peut être ventilé par analytique (lien avec la comptabilité analytique)

---

### 4.9 Module Reporting & Tableaux de Bord

**Objectif :** Fournir une vision synthétique et en temps quasi-réel de la performance de l'entreprise à travers des indicateurs clés et des rapports configurables.

**Acteurs :** Direction générale, Responsables de département, Analystes

**Fonctionnalités clés :**

| Réf | Fonctionnalité | Description |
|-----|---------------|-------------|
| RPT-01 | Tableaux de bord personnalisables | Widgets drag-and-drop, KPIs configurables |
| RPT-02 | Rapports standards | CA, marge, trésorerie, créances, stock, HR |
| RPT-03 | Rapports personnalisés | Constructeur de rapports par filtres/groupes |
| RPT-04 | Exports | PDF, Excel, CSV |
| RPT-05 | Planification rapports | Envoi automatique par email (hebdomadaire, mensuel) |
| RPT-06 | Comparaison N/N-1 | Analyse comparative inter-périodes |

**Indicateurs clés pré-configurés :**
- CA du mois, cumul annuel, comparaison N-1
- Marge brute et nette par produit/service
- Créances échues et non échues
- Trésorerie prévisionnelle
- Masse salariale / CA
- Top 10 clients, Top 10 produits
- Taux de conversion CRM

---

## 5. ARCHITECTURE TECHNIQUE RECOMMANDÉE

### 5.1 Recommandation : Monolithe Modulaire

**Verdict : Monolithe modulaire** — choix recommandé pour SolixERP en Phase 1 et 2.

**Justification comparative :**

| Critère | Monolithe Modulaire | Microservices |
|---------|-------------------|---------------|
| **Complexité de déploiement** | ✅ Faible — un seul artéfact | ❌ Élevée — orchestration nécessaire |
| **Complexité de développement** | ✅ Modérée | ❌ Très élevée (communication inter-services) |
| **Taille d'équipe requise** | ✅ 4-8 développeurs | ❌ 15+ développeurs |
| **Performance locale** | ✅ Appels in-process | ❌ Latence réseau inter-services |
| **Transactionnalité** | ✅ ACID native | ❌ Saga pattern complexe |
| **Coût d'infrastructure** | ✅ Serveur unique possible | ❌ Kubernetes, registres, gateways |
| **Déploiement on-premise** | ✅ Simple | ❌ Complexe |
| **Évolutivité future** | ✅ Extraction progressive de services | ⚠️ Over-engineering en phase initiale |
| **Contexte Cameroun** | ✅ Adapté aux contraintes infra | ❌ Inadapté (réseau instable) |

Les entreprises en Afrique font face à des déficits d'infrastructure, un manque de compétences, et des défis d'intégration numérique, avec notamment des problèmes de connectivité dans les zones rurales. Le monolithe modulaire est le choix pragmatique qui permet un déploiement simple tout en préservant la capacité d'extraction future vers des microservices si la charge l'exige.

### 5.2 Schéma d'architecture

```
┌──────────────────────────────────────────────────────────────────────┐
│                         CLIENTS                                       │
│    ┌──────────┐    ┌──────────────┐    ┌──────────────────┐          │
│    │ Navigateur│    │ Application  │    │ Services tiers   │          │
│    │ (React)  │    │ Mobile (PWA) │    │ (Webhooks/API)   │          │
│    └────┬─────┘    └──────┬───────┘    └────────┬─────────┘          │
└─────────┼─────────────────┼─────────────────────┼────────────────────┘
          │                 │                     │
          ▼                 ▼                     ▼
┌──────────────────────────────────────────────────────────────────────┐
│                    REVERSE PROXY / LOAD BALANCER                      │
│                         (Nginx / Traefik)                             │
│                    + Rate Limiting + SSL Termination                   │
└────────────────────────────┬─────────────────────────────────────────┘
                             │
                             ▼
┌──────────────────────────────────────────────────────────────────────┐
│                     API GATEWAY LAYER                                  │
│              ┌─────────────────────────────┐                          │
│              │   FastAPI Application        │                          │
│              │   ┌─────────────────────┐   │                          │
│              │   │ Auth Middleware      │   │                          │
│              │   │ (JWT Validation)     │   │                          │
│              │   ├─────────────────────┤   │                          │
│              │   │ RBAC Middleware      │   │                          │
│              │   ├─────────────────────┤   │                          │
│              │   │ Rate Limit MW       │   │                          │
│              │   ├─────────────────────┤   │                          │
│              │   │ Audit Log MW        │   │                          │
│              │   └─────────────────────┘   │                          │
│              └──────────────┬──────────────┘                          │
└─────────────────────────────┼────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────────┐
│                   MODULE REGISTRY (Noyau)                              │
│  ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐            │
│  │  CRM   │ │ Ventes │ │ Achats │ │ Stock  │ │ Compta │            │
│  └───┬────┘ └───┬────┘ └───┬────┘ └───┬────┘ └───┬────┘            │
│  ┌───┴────┐ ┌───┴────┐ ┌───┴────┐                                    │
│  │   RH   │ │ Projets│ │Reporting│                                    │
│  └───┬────┘ └───┬────┘ └───┬────┘                                    │
│      │          │          │                                          │
│      ▼          ▼          ▼                                          │
│  ┌──────────────────────────────────────────┐                        │
│  │     SERVICE LAYER (Business Logic)        │                        │
│  │  ┌──────────────────────────────────────┐│                        │
│  │  │    DOMAIN LAYER (Entities/Rules)     ││                        │
│  │  │  ┌──────────────────────────────────┐││                        │
│  │  │  │  REPOSITORY LAYER (SQLAlchemy)   │││                        │
│  │  │  └──────────────────────────────────┘││                        │
│  │  └──────────────────────────────────────┘│                        │
│  └──────────────────────────────────────────┘                        │
└────────────────────────────┬─────────────────────────────────────────┘
                             │
              ┌──────────────┼──────────────┐
              ▼              ▼              ▼
     ┌────────────┐  ┌────────────┐  ┌────────────┐
     │ PostgreSQL │  │   Redis    │  │  MinIO/S3  │
     │ (Données)  │  │  (Cache)   │  │ (Fichiers) │
     └────────────┘  └────────────┘  └────────────┘
```

### 5.3 Architecture en couches (Clean Architecture)

```
┌─────────────────────────────────────────────┐
│  Presentation Layer (API Routes / Schemas)   │  ← FastAPI routers, Pydantic models
├─────────────────────────────────────────────┤
│  Application Layer (Use Cases / Services)    │  ← Orchestration de la logique métier
├─────────────────────────────────────────────┤
│  Domain Layer (Entities / Value Objects)      │  ← Règles métier pures, zéro dépendance
├─────────────────────────────────────────────┤
│  Infrastructure Layer (Repos / External)     │  ← SQLAlchemy, Redis, Email, S3
└─────────────────────────────────────────────┘
```

**Principes architecturaux :**
- **Dependency Inversion** : Les couches hautes dépendent d'abstractions, pas d'implémentations
- **Module Isolation** : Chaque module encapsule ses routes, services, modèles et migrations
- **Event Bus interne** : Communication inter-modules par événements (publication/souscription) pour le découplage
- **Dependency Injection** : Injection de dépendances pour la testabilité

---

## 6. CHOIX TECHNOLOGIQUES JUSTIFIÉS

### 6.1 Backend : Python avec FastAPI

| Critère | FastAPI (recommandé) | Flask | Django | Express.js (Node) |
|---------|---------------------|-------|--------|-------------------|
| **Performance** | ✅ Async natif, ASGI | ⚠️ WSGI sync | ⚠️ WSGI sync | ✅ Async natif |
| **Typage** | ✅ Pydantic natif | ❌ Manuel | ⚠️ Partiel | ❌ Dynamique |
| **Documentation API** | ✅ Auto-générée (OpenAPI) | ❌ Manuelle | ⚠️ DRF limité | ❌ Manuelle |
| **Validation données** | ✅ Automatique (Pydantic) | ❌ Manuelle | ⚠️ Serializers | ❌ Manuelle |
| **Écosystème Python** | ✅ Complet | ✅ Complet | ✅ Complet | ❌ Autre éco |
| **Courbe d'apprentissage** | ✅ Modérée | ✅ Facile | ⚠️ Complexe | ✅ Facile |
| **Scalabilité** | ✅ Excellent | ⚠️ Limité | ⚠️ Moyen | ✅ Bon |

**Justification FastAPI :**
- **Pas de framework « full-stack » imposé** : FastAPI est un micro-framework qui ne dicte pas l'architecture, contrairement à Django. Cela permet d'implémenter une Clean Architecture propre.
- **Performances** : Basé sur Starlette et uvicorn (ASGI), il rivalise avec Node.js/Go pour les I/O concurrents
- **Validation automatique** : Pydantic v2 assure la validation des données entrantes/sortantes avec des performances en Rust
- **Documentation auto-générée** : Swagger UI et ReDoc disponibles nativement — crucial pour une API-first
- **Websockets natifs** : Pour les notifications temps réel futures

### 6.2 Frontend : React.js

| Critère | React.js (imposé) | Justification complémentaire |
|---------|-------------------|------------------------------|
| **Écosystème** | ✅ Le plus large | Bibliothèques UI, state management, tooling |
| **Recrutement** | ✅ Pool de développeurs le plus grand | Pertinent pour le recrutement au Cameroun |
| **Performance** | ✅ Virtual DOM, lazy loading | Optimisé pour les connexions lentes |
| **PWA** | ✅ Support natif | Mode hors ligne possible via Service Workers |

**Stack React recommandée :**
- **State management** : Zustand (léger) ou Redux Toolkit (complexe)
- **Routing** : React Router v6
- **UI Components** : Ant Design ou Mantine (complets, accessibles)
- **Formulaires** : React Hook Form + Zod (validation)
- **Data fetching** : TanStack Query (React Query)
- **Tableaux** : TanStack Table
- **Graphiques** : Recharts ou Nivo
- **Internationalisation** : react-i18next

### 6.3 Base de données : PostgreSQL

| Critère | PostgreSQL (imposé) | MySQL | MongoDB |
|---------|-------------------|-------|---------|
| **Conformité ACID** | ✅ Complète | ✅ Complète | ⚠️ Partielle |
| **JSON/JSONB** | ✅ Natif + indexable | ⚠️ Basique | ✅ Natif |
| **Extensions** | ✅ Riche (PostGIS, pg_trgm) | ⚠️ Limitées | ❌ N/A |
| **Performances analytiques** | ✅ Excellentes | ⚠️ Moyennes | ⚠️ Limitées |
| **Multi-tenant** | ✅ Schemas natifs | ❌ Bases séparées | ⚠️ Collections |
| **Licence** | ✅ 100 % libre | ⚠️ Oracle-owned | ✅ SSPL |

**Justification :** PostgreSQL est le choix naturel pour un ERP comptable où l'intégrité transactionnelle est non-négociable. Le support des schemas permet une isolation multi-tenant élégante.

### 6.4 ORM : SQLAlchemy 2.0

SQLAlchemy 2.0 est recommandé avec le style déclaratif moderne et le support async natif (via asyncpg). Il offre :
- Mapping ORM complet avec relations complexes
- Support des migrations via Alembic
- Compatibilité async pour FastAPI
- Requêtes SQL brutes possibles pour l'optimisation

### 6.5 API : REST (avec possibilité GraphQL future)

| Critère | REST (recommandé) | GraphQL |
|---------|-------------------|---------|
| **Simplicité** | ✅ Conventionnel, bien compris | ⚠️ Courbe d'apprentissage |
| **Caching** | ✅ HTTP natif (ETag, Cache-Control) | ❌ Complexe |
| **Outils / Monitoring** | ✅ Matures | ⚠️ En évolution |
| **Upload fichiers** | ✅ Natif multipart | ❌ Hack nécessaire |
| **Équipe Cameroun** | ✅ Compétences disponibles | ⚠️ Rare |

**Justification REST :** Pour un ERP, les opérations CRUD sont prépondérantes et se mappent naturellement sur les verbes HTTP. Le caching HTTP natif est un avantage majeur pour la performance. GraphQL pourra être introduit en Phase 3 pour le reporting avancé et les agrégations complexes.

---

## 7. MODÉLISATION DES DONNÉES ET STRUCTURE DU PROJET

### 7.1 Structure du projet

```
solixerp/
│
├── solixerp.conf                     # Fichier de configuration principal
├── docker-compose.yml                # Orchestration Docker
├── Dockerfile                        # Image de production
├── Makefile                          # Commandes utilitaires
├── alembic.ini                       # Configuration Alembic (migrations)
├── README.md
├── requirements.txt
├── pyproject.toml
│
├── core/                             # ═══ NOYAU PRINCIPAL DE L'ERP ═══
│   ├── __init__.py
│   ├── app.py                        # Point d'entrée FastAPI, chargement des modules
│   ├── config.py                     # Chargement du solixerp.conf
│   ├── database.py                   # Connexion DB, session factory
│   ├── security.py                   # JWT, hashing, middlewares auth
│   ├── permissions.py                # Système RBAC
│   ├── events.py                     # Event bus interne (pub/sub)
│   ├── exceptions.py                 # Exceptions métier partagées
│   ├── schemas.py                    # Schemas Pydantic partagés
│   ├── utils.py                      # Utilitaires communs
│   ├── module_loader.py              # Chargeur dynamique de modules
│   │
│   ├── models/                       # Modèles SQLAlchemy partagés
│   │   ├── base.py                   # Classe de base (BaseModel)
│   │   ├── user.py                   # Utilisateurs, rôles, permissions
│   │   ├── company.py                # Sociétés
│   │   ├── sequence.py               # Séquences de numérotation
│   │   └── audit.py                  # Logs d'audit
│   │
│   ├── middleware/                    # Middlewares FastAPI
│   │   ├── auth.py
│   │   ├── rbac.py
│   │   ├── audit.py
│   │   ├── tenant.py                 # Résolution du tenant
│   │   └── rate_limit.py
│   │
│   └── services/                     # Services partagés
│       ├── email.py
│       ├── notification.py
│       ├── file_storage.py
│       └── cache.py
│
├── modules/                          # ═══ MODULES DE BASE ═══
│   ├── __init__.py
│   │
│   ├── crm/                          # Module CRM
│   │   ├── __init__.py               # Manifest du module (dépendances, version)
│   │   ├── manifest.json             # Métadonnées du module
│   │   ├── models/                   # Modèles SQLAlchemy du CRM
│   │   │   ├── lead.py
│   │   │   ├── opportunity.py
│   │   │   └── activity.py
│   │   ├── schemas/                  # Schemas Pydantic (request/response)
│   │   │   ├── lead_schema.py
│   │   │   └── opportunity_schema.py
│   │   ├── services/                 # Logique métier
│   │   │   ├── lead_service.py
│   │   │   └── pipeline_service.py
│   │   ├── repositories/             # Accès données
│   │   │   └── lead_repository.py
│   │   ├── routes/                   # Routes API
│   │   │   └── crm_routes.py
│   │   ├── events/                   # Événements émis/écoutés
│   │   │   └── crm_events.py
│   │   ├── migrations/               # Migrations Alembic spécifiques
│   │   │   └── versions/
│   │   └── tests/                    # Tests unitaires et intégration
│   │       ├── test_lead_service.py
│   │       └── test_crm_routes.py
│   │
│   ├── sales/                        # Module Ventes (même structure)
│   ├── purchase/                     # Module Achats
│   ├── inventory/                    # Module Stocks
│   ├── accounting/                   # Module Comptabilité
│   ├── hr/                           # Module RH & Paie
│   ├── project/                      # Module Projets
│   └── reporting/                    # Module Reporting
│
├── enterprise/                       # ═══ MODULES ENTREPRISE (Premium) ═══
│   ├── __init__.py
│   ├── manufacturing/                # Module Production/MRP
│   ├── pos/                          # Point de Vente
│   ├── ecommerce/                    # E-commerce
│   ├── fleet/                        # Gestion de flotte
│   └── bi/                           # Business Intelligence avancée
│
├── custom/                           # ═══ MODULES TIERS / PERSONNALISÉS ═══
│   ├── __init__.py
│   └── README.md                     # Guide de développement de modules custom
│
├── migrations/                       # Migrations Alembic globales
│   ├── env.py
│   └── versions/
│
├── static/                           # Fichiers statiques
├── templates/                        # Templates (emails, PDF)
│   ├── emails/
│   └── reports/
│       ├── invoice.html
│       ├── payslip.html
│       └── dsf.html
│
└── tests/                            # Tests globaux
    ├── conftest.py
    ├── test_core/
    └── test_integration/
```

### 7.2 Fichier de configuration : `solixerp.conf`

```ini
[server]
host = 0.0.0.0
port = 8069
workers = 4
debug = false
log_level = info
log_file = /var/log/solixerp/server.log

[database]
host = localhost
port = 5432
name = solixerp
user = solixerp
password = ${DB_PASSWORD}          # Variable d'environnement
max_connections = 20
ssl = false

[redis]
host = localhost
port = 6379
db = 0
password = ${REDIS_PASSWORD}

[security]
secret_key = ${SECRET_KEY}
jwt_algorithm = HS256
jwt_expiration_minutes = 480       # 8 heures
jwt_refresh_expiration_days = 30
password_min_length = 8
max_login_attempts = 5
lockout_duration_minutes = 30

[storage]
type = local                        # local | s3 | minio
path = /var/lib/solixerp/filestore
max_upload_size_mb = 25

[email]
smtp_host = smtp.example.com
smtp_port = 587
smtp_user = noreply@solixerp.com
smtp_password = ${SMTP_PASSWORD}
smtp_tls = true
from_address = SolixERP <noreply@solixerp.com>

[modules]
base_path = modules
enterprise_path = enterprise
custom_path = custom
auto_install = core,sales,accounting

[locale]
default_language = fr_CM
default_timezone = Africa/Douala
default_currency = XAF
date_format = dd/MM/yyyy

[tenant]
mode = single                       # single | multi
schema_prefix = tenant_
```

### 7.3 Manifest de module : `manifest.json`

Chaque module (base, enterprise ou custom) contient un fichier `manifest.json` :

```json
{
  "name": "sales",
  "display_name": "Gestion des Ventes",
  "version": "1.0.0",
  "summary": "Gestion des devis, commandes, factures et encaissements",
  "description": "Module complet de gestion du cycle de vente...",
  "author": "SolixERP Team",
  "category": "Sales",
  "depends": ["core", "inventory", "accounting"],
  "auto_install": false,
  "installable": true,
  "license": "LGPL-3",
  "data": {
    "models": ["models/quote.py", "models/invoice.py"],
    "routes": ["routes/sales_routes.py"],
    "migrations": "migrations/",
    "seed_data": "data/initial_data.json"
  },
  "hooks": {
    "post_install": "hooks.post_install",
    "pre_uninstall": "hooks.pre_uninstall"
  }
}
```

### 7.4 Chargeur dynamique de modules : `module_loader.py`

**Principe de fonctionnement :**

1. Au démarrage, le noyau lit `solixerp.conf` pour identifier les chemins des modules
2. Il scanne les répertoires `modules/`, `enterprise/` et `custom/`
3. Pour chaque répertoire contenant un `manifest.json`, il vérifie :
   - `installable == true`
   - Les dépendances sont satisfaites (résolution de graphe)
   - Le module est activé dans la base de données
4. Les modules sont chargés dans l'ordre topologique des dépendances
5. Les routes API de chaque module sont montées dynamiquement sur le routeur FastAPI
6. Les modèles SQLAlchemy sont enregistrés dans le metadata global

### 7.5 Entités principales et relations

```
┌─────────────┐      ┌─────────────┐      ┌──────────────┐
│   Company   │──1:N─│    User     │──N:M─│     Role     │
│             │      │             │      │              │
│ - name      │      │ - email     │      │ - name       │
│ - niu       │      │ - password  │      │ - permissions│
│ - currency  │      │ - company_id│      └──────────────┘
│ - fiscal_yr │      └──────┬──────┘
└──────┬──────┘             │
       │                    │
       │      ┌─────────────┼──────────────────┐
       │      │             │                  │
       ▼      ▼             ▼                  ▼
┌────────────┐  ┌────────────┐  ┌─────────────┐  ┌────────────┐
│  Partner   │  │   Product  │  │   Account   │  │  Employee  │
│ (Contact)  │  │            │  │  (Comptable)│  │            │
│ - type     │  │ - name     │  │ - code      │  │ - partner  │
│   (client/ │  │ - type     │  │ - name      │  │ - contract │
│   fourniss)│  │   (bien/   │  │ - type      │  │ - salary   │
│ - niu      │  │   service) │  │ - parent_id │  │ - cnps_no  │
│ - address  │  │ - price    │  │ - company_id│  │ - dept_id  │
└──────┬─────┘  │ - tax_ids  │  └──────┬──────┘  └─────┬──────┘
       │        │ - category │         │                │
       │        └─────┬──────┘         │                │
       │              │                │                │
       ▼              ▼                ▼                ▼
┌──────────────────────────────────────────────────────────┐
│                     TRANSACTIONS                          │
│                                                          │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌─────────┐ │
│  │  Quote   │  │  Order   │  │ Invoice  │  │ Payment │ │
│  │ (Devis)  │→ │(Commande)│→ │(Facture) │→ │(Paiem.) │ │
│  │          │  │          │  │          │  │         │ │
│  │ - lines[]│  │ - lines[]│  │ - lines[]│  │ - amount│ │
│  │ - status │  │ - status │  │ - status │  │ - method│ │
│  │ - partner│  │ - partner│  │ - tax    │  │ - ref   │ │
│  └──────────┘  └──────────┘  │ - journal│  └─────────┘ │
│                              │   entries│               │
│  ┌──────────┐  ┌──────────┐ └────┬─────┘               │
│  │ Purchase │  │ Stock    │      │                      │
│  │  Order   │  │ Move     │      ▼                      │
│  │          │  │          │  ┌──────────┐               │
│  │ - lines[]│  │ - product│  │ Journal  │               │
│  │ - vendor │  │ - qty    │  │  Entry   │               │
│  │ - status │  │ - src    │  │          │               │
│  └──────────┘  │ - dest   │  │ - debit  │               │
│                └──────────┘  │ - credit │               │
│                              │ - account│               │
│                              └──────────┘               │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐              │
│  │  Leave   │  │ Payslip  │  │  Project │              │
│  │ (Congé)  │  │ (Paie)   │  │          │              │
│  │          │  │          │  │ - tasks[]│              │
│  │ - type   │  │ - lines[]│  │ - budget │              │
│  │ - days   │  │ - cnps   │  │ - status │              │
│  │ - status │  │ - irpp   │  └──────────┘              │
│  └──────────┘  │ - net    │                             │
│                └──────────┘                             │
└──────────────────────────────────────────────────────────┘
```

### 7.6 Entités clés — Descriptions

| Entité | Table | Description |
|--------|-------|-------------|
| `Company` | `companies` | Entité juridique (société, établissement) |
| `User` | `users` | Utilisateur du système (authentification) |
| `Role` | `roles` | Rôle RBAC (Admin, Comptable, Commercial...) |
| `Permission` | `permissions` | Permission granulaire (module.action.objet) |
| `Partner` | `partners` | Contact unifié (client, fournisseur, ou les deux) |
| `Product` | `products` | Bien ou service commercialisé |
| `ProductCategory` | `product_categories` | Catégorisation hiérarchique des produits |
| `Tax` | `taxes` | Taxes applicables (TVA 19,25 %, exonéré, etc.) |
| `Account` | `accounts` | Compte du plan comptable OHADA |
| `JournalEntry` | `journal_entries` | Écriture comptable (en-tête) |
| `JournalEntryLine` | `journal_entry_lines` | Ligne d'écriture (débit/crédit) |
| `Journal` | `journals` | Journal comptable (achats, ventes, banque, OD) |
| `FiscalYear` | `fiscal_years` | Exercice comptable |
| `Quote` | `quotes` | Devis commercial |
| `SaleOrder` | `sale_orders` | Bon de commande client |
| `Invoice` | `invoices` | Facture (client ou fournisseur) |
| `Payment` | `payments` | Paiement/encaissement |
| `PurchaseOrder` | `purchase_orders` | Bon de commande fournisseur |
| `Warehouse` | `warehouses` | Entrepôt physique |
| `StockMove` | `stock_moves` | Mouvement de stock |
| `StockQuant` | `stock_quants` | Quantité en stock par emplacement |
| `Employee` | `employees` | Employé (lié à un Partner) |
| `Contract` | `contracts` | Contrat de travail (CDD/CDI) |
| `Leave` | `leaves` | Demande de congé |
| `Payslip` | `payslips` | Bulletin de paie |
| `PayslipLine` | `payslip_lines` | Ligne de bulletin (rubrique de paie) |
| `Project` | `projects` | Projet |
| `Task` | `tasks` | Tâche de projet |
| `Timesheet` | `timesheets` | Feuille de temps |
| `AuditLog` | `audit_logs` | Journal d'audit |

### 7.7 Modèle de base SQLAlchemy

```python
# core/models/base.py
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column
from sqlalchemy import DateTime, func, Integer, String, Boolean
from datetime import datetime
import uuid

class BaseModel(DeclarativeBase):
    """Modèle de base partagé par toutes les entités SolixERP."""

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    uuid: Mapped[str] = mapped_column(String(36), default=lambda: str(uuid.uuid4()), unique=True)
    active: Mapped[bool] = mapped_column(Boolean, default=True)
    created_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.now(), onupdate=func.now())
    created_by: Mapped[int | None] = mapped_column(Integer, nullable=True)
    updated_by: Mapped[int | None] = mapped_column(Integer, nullable=True)
    company_id: Mapped[int | None] = mapped_column(Integer, nullable=True)
```

---

## 8. GESTION DES UTILISATEURS ET SÉCURITÉ

### 8.1 Authentification

**Mécanisme principal : JWT (JSON Web Tokens)**

| Aspect | Spécification |
|--------|--------------|
| **Algorithme** | HS256 (HMAC-SHA256) — RS256 en option pour multi-service |
| **Access Token** | Durée de vie : 8h (configurable dans `solixerp.conf`) |
| **Refresh Token** | Durée de vie : 30 jours, stocké en base, révocable |
| **Stockage côté client** | HttpOnly Secure Cookie (access) + localStorage (refresh) |
| **Hashing mot de passe** | bcrypt avec salt automatique (cost factor 12) |
| **MFA** | TOTP (Google Authenticator) — optionnel, activable par rôle |
| **OAuth2** | Prévu Phase 2 (Google, Microsoft) pour SSO entreprise |

**Flux d'authentification :**

```
Client                    API                      Base de données
  │                        │                            │
  │── POST /auth/login ───▶│                            │
  │   {email, password}    │── Vérifier identifiants ──▶│
  │                        │◀── User trouvé ────────────│
  │                        │── Vérifier bcrypt hash     │
  │                        │── Générer access_token     │
  │                        │── Générer refresh_token    │
  │                        │── Sauver refresh_token ───▶│
  │◀── 200 OK ────────────│                            │
  │   {access_token,       │                            │
  │    refresh_token}      │                            │
  │                        │                            │
  │── GET /api/v1/... ────▶│                            │
  │   Authorization:       │── Valider JWT              │
  │   Bearer <token>       │── Extraire user_id + rôles │
  │                        │── Vérifier permissions      │
  │◀── 200 Data ──────────│                            │
```

### 8.2 RBAC (Role-Based Access Control)

**Modèle de permissions : Module.Objet.Action**

```
Format : <module>.<objet>.<action>

Exemples :
  sales.invoice.create     → Créer une facture
  sales.invoice.read       → Voir les factures
  sales.invoice.update     → Modifier un brouillon de facture
  sales.invoice.delete     → Supprimer un brouillon
  sales.invoice.validate   → Valider (confirmer) une facture
  accounting.journal.post  → Comptabiliser une écriture
  hr.payslip.approve       → Approuver un bulletin de paie
```

**Rôles pré-définis :**

| Rôle | Description | Permissions clés |
|------|-------------|-----------------|
| `super_admin` | Administrateur système | Toutes les permissions |
| `admin` | Administrateur société | Toutes sauf configuration système |
| `accountant` | Comptable | Comptabilité (CRUD), Ventes/Achats (lecture), DSF |
| `sales_manager` | Responsable commercial | CRM + Ventes (CRUD), Reporting ventes |
| `sales_rep` | Commercial | CRM + Ventes (CRUD propres), pas de validation |
| `purchase_manager` | Responsable achats | Achats (CRUD), Stock (lecture), Fournisseurs |
| `warehouse_manager` | Responsable logistique | Stock (CRUD), Ventes/Achats (lecture) |
| `hr_manager` | Responsable RH | RH (CRUD), Paie, CNPS |
| `project_manager` | Chef de projet | Projets (CRUD), Feuilles de temps |
| `employee` | Employé standard | Self-service (congés, profil, feuilles de temps) |
| `auditor` | Auditeur (lecture seule) | Lecture sur tous les modules |

### 8.3 Règles d'enregistrement (Record Rules)

Au-delà des permissions par action, SolixERP implémente des **rules d'enregistrement** qui filtrent les données visibles :

```python
# Exemple : Un commercial ne voit que ses propres devis
{
    "model": "Quote",
    "domain": [("user_id", "=", current_user.id)],
    "groups": ["sales_rep"],
    "perm_read": True,
    "perm_write": True
}

# Un responsable commercial voit tous les devis de son équipe
{
    "model": "Quote",
    "domain": [("team_id", "=", current_user.team_id)],
    "groups": ["sales_manager"],
    "perm_read": True,
    "perm_write": True
}
```

### 8.4 Audit Log

Chaque action critique est journalisée dans la table `audit_logs` :

| Champ | Description |
|-------|-------------|
| `user_id` | Utilisateur ayant effectué l'action |
| `action` | CREATE, UPDATE, DELETE, VALIDATE, LOGIN, LOGOUT, EXPORT |
| `model` | Modèle concerné (ex. `Invoice`) |
| `record_id` | ID de l'enregistrement |
| `old_values` | Valeurs avant modification (JSON) |
| `new_values` | Valeurs après modification (JSON) |
| `ip_address` | Adresse IP |
| `user_agent` | Navigateur/client |
| `timestamp` | Horodatage précis (UTC) |

**Règles :**
- Les logs d'audit sont **non modifiables et non supprimables**
- Rétention minimum : 5 ans (conformité fiscale camerounaise)
- Accès réservé aux rôles `super_admin` et `auditor`

### 8.5 Protection des données

| Mesure | Implémentation |
|--------|---------------|
| **Chiffrement au repos** | AES-256 pour les données sensibles (mots de passe, tokens) |
| **Chiffrement en transit** | TLS 1.3 obligatoire |
| **Injection SQL** | Prévenue par SQLAlchemy (parameterized queries) |
| **XSS** | Content-Security-Policy headers + sanitization React |
| **CSRF** | Double submit cookie + SameSite=Strict |
| **Rate Limiting** | 100 requêtes/minute par IP (configurable) |
| **Brute Force** | Verrouillage après 5 tentatives (30 min) |
| **CORS** | Origines autorisées configurables |
| **Headers de sécurité** | X-Frame-Options, X-Content-Type-Options, HSTS |

---

## 9. API ET COMMUNICATION ENTRE SERVICES

### 9.1 Conventions API REST

**Base URL :** `https://api.solixerp.com/api/v1/`

**Conventions de nommage :**
- Ressources au pluriel : `/invoices`, `/partners`, `/products`
- Sous-ressources pour les relations : `/invoices/{id}/lines`, `/invoices/{id}/payments`
- Actions non-CRUD en POST : `/invoices/{id}/validate`, `/invoices/{id}/cancel`
- Filtres en query string : `?status=draft&partner_id=42&date_gte=2026-01-01`

### 9.2 Endpoints clés par module

#### Module Ventes

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| `GET` | `/api/v1/quotes` | Lister les devis (paginé, filtrable) |
| `POST` | `/api/v1/quotes` | Créer un devis |
| `GET` | `/api/v1/quotes/{id}` | Détail d'un devis |
| `PUT` | `/api/v1/quotes/{id}` | Modifier un devis |
| `POST` | `/api/v1/quotes/{id}/confirm` | Convertir en commande |
| `POST` | `/api/v1/quotes/{id}/pdf` | Générer le PDF |
| `GET` | `/api/v1/invoices` | Lister les factures |
| `POST` | `/api/v1/invoices` | Créer une facture |
| `POST` | `/api/v1/invoices/{id}/validate` | Valider la facture |
| `POST` | `/api/v1/invoices/{id}/payments` | Enregistrer un paiement |

#### Module Comptabilité

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| `GET` | `/api/v1/accounts` | Plan comptable |
| `GET` | `/api/v1/journal-entries` | Écritures comptables |
| `POST` | `/api/v1/journal-entries` | Créer une écriture |
| `POST` | `/api/v1/journal-entries/{id}/post` | Comptabiliser |
| `GET` | `/api/v1/reports/balance-sheet` | Bilan |
| `GET` | `/api/v1/reports/income-statement` | Compte de résultat |
| `GET` | `/api/v1/reports/trial-balance` | Balance générale |
| `GET` | `/api/v1/reports/vat-return` | Déclaration TVA |
| `POST` | `/api/v1/reports/dsf/generate` | Générer la DSF |

### 9.3 Format des réponses

**Succès (liste paginée) :**

```json
{
  "status": "success",
  "data": {
    "items": [...],
    "pagination": {
      "page": 1,
      "page_size": 20,
      "total_items": 142,
      "total_pages": 8
    }
  },
  "meta": {
    "request_id": "req_abc123",
    "timestamp": "2026-03-27T10:30:00Z"
  }
}
```

**Erreur :**

```json
{
  "status": "error",
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Données de facture invalides",
    "details": [
      {
        "field": "partner_id",
        "message": "Le client est obligatoire",
        "code": "required"
      },
      {
        "field": "lines",
        "message": "La facture doit contenir au moins une ligne",
        "code": "min_length"
      }
    ]
  },
  "meta": {
    "request_id": "req_def456",
    "timestamp": "2026-03-27T10:31:00Z"
  }
}
```

### 9.4 Versioning

- URL-based : `/api/v1/...`, `/api/v2/...`
- Politique : v1 maintenue pendant 12 mois minimum après sortie de v2
- Header `X-API-Version` en réponse pour confirmation

### 9.5 Gestion des erreurs — Codes HTTP

| Code | Usage |
|------|-------|
| `200` | Succès (GET, PUT) |
| `201` | Création réussie (POST) |
| `204` | Suppression réussie (DELETE) |
| `400` | Erreur de validation |
| `401` | Non authentifié |
| `403` | Non autorisé (permission insuffisante) |
| `404` | Ressource non trouvée |
| `409` | Conflit (ex. facture déjà validée) |
| `422` | Entité non traitable (règle métier violée) |
| `429` | Rate limit dépassé |
| `500` | Erreur serveur |

### 9.6 Communication inter-modules

Les modules communiquent via un **Event Bus synchrone interne** :

```python
# Module Ventes → Événement publié lors de la validation d'une facture
event_bus.emit("invoice.validated", {
    "invoice_id": 42,
    "partner_id": 15,
    "total_ttc": 5068125,
    "lines": [...]
})

# Module Comptabilité → Souscription à l'événement
@event_bus.on("invoice.validated")
def create_accounting_entries(data):
    # Génération automatique des écritures comptables
    ...

# Module Stock → Souscription à l'événement
@event_bus.on("invoice.validated")
def update_stock(data):
    # Mise à jour des quantités en stock
    ...
```

---

## 10. UX/UI

### 10.1 Principes directeurs

| Principe | Application |
|----------|-------------|
| **Efficacité** | Maximum 3 clics pour toute action courante |
| **Clarté** | Libellés en français (par défaut), terminologie métier camerounaise |
| **Consistance** | Design system unifié, composants réutilisables |
| **Tolérance à l'erreur** | Confirmations pour actions irréversibles, messages d'erreur explicites |
| **Performance perçue** | Skeleton loaders, pagination, chargement progressif |
| **Accessibilité** | WCAG 2.1 niveau AA |

### 10.2 Layout principal

```
┌─────────────────────────────────────────────────────────┐
│  ┌──────┐  SolixERP    🔍 Recherche...    🔔  👤 User  │  ← Top Bar
├──┼──────┼───────────────────────────────────────────────┤
│  │ 🏠   │                                               │
│  │      │   ┌─────────────────────────────────────────┐ │
│  │ 📊   │   │  Breadcrumb > Module > Vue actuelle     │ │
│  │ CRM  │   ├─────────────────────────────────────────┤ │
│  │      │   │                                         │ │
│  │ 💰   │   │         ZONE DE CONTENU                 │ │
│  │Ventes│   │                                         │ │
│  │      │   │    (Liste / Kanban / Formulaire /        │ │
│  │ 🛒   │   │     Calendrier / Graphique)             │ │
│  │Achats│   │                                         │ │
│  │      │   │                                         │ │
│  │ 📦   │   │                                         │ │
│  │Stock │   │                                         │ │
│  │      │   │                                         │ │
│  │ 📒   │   │                                         │ │
│  │Compta│   │                                         │ │
│  │      │   │                                         │ │
│  │ 👥   │   │                                         │ │
│  │ RH   │   └─────────────────────────────────────────┘ │
│  │      │                                               │
│  │ 📋   │   ┌─────────────────────────────────────────┐ │
│  │Projet│   │  Barre d'actions contextuelle            │ │
│  │      │   │  [+ Nouveau] [Filtrer] [Grouper] [Export]│ │
│  │ ⚙️   │   └─────────────────────────────────────────┘ │
│  │Config│                                               │
│  └──────┘                                               │
└─────────────────────────────────────────────────────────┘
     ↑ Sidebar (rétractable)
```

### 10.3 Composants clés du Design System

| Composant | Usage | Spécification |
|-----------|-------|--------------|
| **DataTable** | Listes paginées, triables, filtrables | Sélection multiple, inline edit, export |
| **KanbanBoard** | Pipeline CRM, tâches, commandes | Drag & drop, colonnes configurables |
| **FormBuilder** | Tous les formulaires de saisie | Validation en temps réel, sections collapsibles |
| **Dashboard Widget** | KPIs, graphiques, compteurs | Rafraîchissement auto, drag-and-drop layout |
| **StatusBadge** | États des documents | Couleurs : Brouillon(gris), Confirmé(bleu), Validé(vert), Annulé(rouge) |
| **FileUploader** | Documents, pièces jointes | Drag & drop, prévisualisation, limite 25 Mo |
| **TreeView** | Plan comptable, organigramme, catégories | Expand/collapse, recherche |
| **PDFViewer** | Prévisualisation factures, bulletins | Intégré, impression directe |
| **DatePicker** | Sélection de dates/périodes | Format dd/MM/yyyy, range picker |
| **CurrencyInput** | Saisie de montants | Formatage FCFA automatique (ex. 1 250 000) |

### 10.4 Responsive Design

| Breakpoint | Device | Adaptation |
|-----------|--------|------------|
| `< 768px` | Mobile | Sidebar masquée, navigation burger, tableaux scrollables |
| `768–1024px` | Tablette | Sidebar icônes seules, formulaires empilés |
| `> 1024px` | Desktop | Layout complet avec sidebar étendue |

### 10.5 Mode hors ligne (PWA)

Fonctionnalités disponibles offline via Service Workers :
- Consultation des fiches clients/produits (cache)
- Saisie de brouillons (synchronisés au retour en ligne)
- Consultation du stock (dernière synchronisation)

---

## 11. PERFORMANCE ET SCALABILITÉ

### 11.1 Benchmarks cibles

| Métrique | Cible | Mesure |
|----------|-------|--------|
| **Temps de réponse API (P50)** | < 100ms | Endpoint GET simple |
| **Temps de réponse API (P95)** | < 200ms | Endpoint avec filtres/jointures |
| **Temps de réponse API (P99)** | < 500ms | Rapports complexes |
| **Rendu page frontend** | < 2s | First Contentful Paint |
| **Génération PDF facture** | < 3s | Facture standard |
| **Génération DSF** | < 30s | Année complète, 10 000 écritures |
| **Calcul paie** | < 60s | 100 bulletins simultanés |
| **Utilisateurs simultanés** | 200 | Par instance (monolithe) |

### 11.2 Stratégie de caching

```
┌──────────┐     ┌──────────┐     ┌──────────┐
│  Client   │────│  Nginx   │────│  FastAPI  │
│ (Browser) │    │ (Static  │    │           │
│           │    │  cache)  │    │  ┌──────┐ │     ┌──────────┐
│ Cache L1: │    │          │    │  │Redis │ │────│PostgreSQL│
│ React     │    │ Cache L2:│    │  │Cache │ │    │          │
│ Query     │    │ Proxy    │    │  │ L3   │ │    │          │
│ (5-15min) │    │ (assets) │    │  └──────┘ │    │          │
└──────────┘     └──────────┘    └──────────┘     └──────────┘
```

| Niveau | Technologie | Données cachées | TTL |
|--------|------------|-----------------|-----|
| **L1 — Client** | React Query / SWR | Listes, fiches (stale-while-revalidate) | 5–15 min |
| **L2 — Proxy** | Nginx | Assets statiques (JS, CSS, images) | 7 jours |
| **L3 — Application** | Redis | Sessions, résultats de requêtes lourdes, permissions utilisateur | 5–60 min |
| **L4 — DB** | PostgreSQL | Vues matérialisées pour les rapports | Rafraîchissement programmé |

### 11.3 Optimisation des requêtes

- **Indexes** : B-tree sur toutes les clés étrangères, colonnes de recherche et de tri
- **Pagination** : Cursor-based pagination (keyset) pour les grandes collections, offset pour les petites
- **Eager loading** : SQLAlchemy `joinedload` / `selectinload` pour éviter le problème N+1
- **Vues matérialisées** : Pour les rapports comptables (balance, grand livre, bilan)
- **Partitionnement** : Par date sur `journal_entry_lines` au-delà de 1M de lignes
- **Connection pooling** : SQLAlchemy pool de 20 connexions (configurable)
- **Requêtes asynchrones** : asyncpg pour les I/O non-bloquantes

### 11.4 Gestion de la montée en charge

| Seuil | Action |
|-------|--------|
| < 50 utilisateurs | Instance unique, PostgreSQL local |
| 50–200 utilisateurs | Ajout Redis, optimisation requêtes |
| 200–500 utilisateurs | Réplication PostgreSQL (read replicas), workers Gunicorn x4 |
| 500–1 000 utilisateurs | Load balancer, instances multiples, sessions Redis |
| > 1 000 utilisateurs | Extraction de services critiques (comptabilité, paie), sharding |

---

## 12. STRATÉGIE DE DÉPLOIEMENT

### 12.1 Conteneurisation Docker

**`Dockerfile` (production) :**

```dockerfile
FROM python:3.12-slim AS base
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

FROM base AS production
COPY . .
ENV SOLIXERP_CONFIG=/app/solixerp.conf
EXPOSE 8069
CMD ["uvicorn", "core.app:app", "--host", "0.0.0.0", "--port", "8069", "--workers", "4"]
```

**`docker-compose.yml` :**

```yaml
version: '3.8'
services:
  app:
    build: .
    ports:
      - "8069:8069"
    environment:
      - DB_PASSWORD=${DB_PASSWORD}
      - SECRET_KEY=${SECRET_KEY}
    depends_on:
      - db
      - redis
    volumes:
      - filestore:/var/lib/solixerp/filestore

  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_DB: solixerp
      POSTGRES_USER: solixerp
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - pgdata:/var/lib/postgresql/data
    ports:
      - "5432:5432"

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"

  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
      - ./ssl:/etc/nginx/ssl

volumes:
  pgdata:
  filestore:
```

### 12.2 Environnements

| Environnement | Objectif | Infrastructure | Accès |
|---------------|----------|----------------|-------|
| **Development** | Développement local | Docker Compose local | Développeurs |
| **Staging** | Tests QA, démo client | VPS (Contabo/Hetzner) ou VM locale | Équipe + testeurs |
| **Production** | Clients réels | Cloud (AWS/GCP) ou serveur dédié on-premise | Clients |

### 12.3 Pipeline CI/CD

```
┌──────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐
│ Push │───▶│  Lint +  │───▶│  Tests   │───▶│  Build   │───▶│  Deploy  │
│ Git  │    │  Format  │    │  (pytest)│    │  Docker  │    │          │
│      │    │ (ruff +  │    │  Unit +  │    │  Image   │    │ Staging  │
│      │    │  black)  │    │  Integ.  │    │          │    │ ou Prod  │
└──────┘    └──────────┘    └──────────┘    └──────────┘    └──────────┘
                                                                 │
            ┌──────────┐                                         │
            │ Alembic  │◀────────────────────────────────────────┘
            │ Migrate  │
            └──────────┘
```

**Outil recommandé :** GitHub Actions (gratuit pour projets open-source) ou GitLab CI

**Règles CI :**
- Tout push sur `main` déclenche le pipeline complet
- Coverage minimum : 70 % (bloquant)
- Aucun merge sans revue de code (PR obligatoire)
- Tags sémantiques (v1.0.0) pour les releases

### 12.4 Options de déploiement

| Option | Pour qui | Avantages | Inconvénients |
|--------|----------|-----------|---------------|
| **Cloud SaaS** (AWS/GCP) | PME, startups | Zéro maintenance, scalable | Coût récurrent, dépendance internet |
| **On-premise** (serveur local) | Grandes entreprises, institutions | Contrôle total, pas de dépendance cloud | Maintenance à charge du client |
| **Hybride** | ETI | Données locales, application cloud | Complexité de synchronisation |
| **VPS dédié** (Hetzner, Contabo) | Budget limité | Bon rapport coût/perf | Maintenance manuelle |

---

## 13. MAINTENANCE ET ÉVOLUTIVITÉ

### 13.1 Versioning des modules

**Versioning sémantique (SemVer)** : `MAJOR.MINOR.PATCH`

| Changement | Version | Exemple |
|-----------|---------|---------|
| **MAJOR** | Breaking change, migration requise | `2.0.0` — Refonte du module comptabilité |
| **MINOR** | Nouvelle fonctionnalité, rétrocompatible | `1.3.0` — Ajout rapport DSF |
| **PATCH** | Correction de bug | `1.3.1` — Fix calcul CAC |

- Chaque module a sa propre version dans `manifest.json`
- Le noyau a sa version globale
- La compatibilité inter-modules est déclarée dans les dépendances du manifest

### 13.2 Gestion des migrations de base de données

**Outil : Alembic** (intégré à SQLAlchemy)

**Stratégie :**
- Chaque module gère ses propres fichiers de migration dans `modules/<module>/migrations/`
- Les migrations globales (tables core) sont dans `migrations/`
- Les migrations sont exécutées dans l'ordre des dépendances des modules
- **Règle absolue** : aucune migration destructive (DROP COLUMN, DROP TABLE) en production sans période de dépréciation de 2 versions

**Commandes :**

```bash
# Générer une migration automatique
make migrate-generate module=sales message="add_discount_field"

# Appliquer les migrations
make migrate-up

# Rollback de la dernière migration
make migrate-down

# Voir le statut des migrations
make migrate-status
```

### 13.3 Documentation technique

| Document | Format | Responsable | Fréquence de mise à jour |
|----------|--------|-------------|-------------------------|
| **API Reference** | OpenAPI 3.0 (auto-générée par FastAPI) | Automatique | À chaque déploiement |
| **Guide développeur module** | Markdown (dans `/docs`) | Lead dev | À chaque version majeure |
| **Architecture Decision Records** | Markdown (ADR-001, ADR-002...) | Architecte | À chaque décision structurante |
| **Changelog** | CHANGELOG.md | Tous les devs | À chaque PR mergée |
| **Guide utilisateur** | Wiki / Help Center | Product owner | À chaque release |
| **Runbook opérationnel** | Markdown | DevOps | Trimestriel |

---

## 14. PLANNING PRÉVISIONNEL

### 14.1 Vue globale

| Phase | Nom | Durée | Début | Fin |
|-------|-----|-------|-------|-----|
| **Phase 0** | Cadrage & Architecture | 4 semaines | S1 | S4 |
| **Phase 1** | Noyau + Modules critiques | 12 semaines | S5 | S16 |
| **Phase 2** | Modules complémentaires | 10 semaines | S17 | S26 |
| **Phase 3** | Tests, QA, Optimisation | 4 semaines | S27 | S30 |
| **Phase 4** | Beta & Corrections | 4 semaines | S31 | S34 |
| **Phase 5** | Lancement v1.0 | 2 semaines | S35 | S36 |
| **Total** | | **36 semaines (~9 mois)** | | |

### 14.2 Détail par phase

#### Phase 0 — Cadrage & Architecture (S1–S4)

| Semaine | Activités |
|---------|-----------|
| S1–S2 | Setup projet (repo Git, CI/CD, Docker, structure répertoires), définition des conventions de code, choix du design system |
| S3 | Implémentation du noyau (BaseModel, config loader, module loader, database setup) |
| S4 | Authentification (JWT), RBAC de base, middleware audit, API health check |

#### Phase 1 — Modules critiques (S5–S16)

| Semaine | Module | Fonctionnalités |
|---------|--------|----------------|
| S5–S6 | **Core avancé** | Multi-société, gestion utilisateurs/rôles, permissions, séquences |
| S7–S8 | **Contacts (Partners)** | CRUD contacts, adresses, catégories, import CSV |
| S7–S8 | **Produits** | CRUD produits/services, catégories, taxes, unités de mesure |
| S9–S10 | **Ventes** | Devis, commandes, facturation, calcul TVA/CAC |
| S11–S12 | **Comptabilité (part 1)** | Plan comptable OHADA, journaux, écritures, grand livre |
| S13–S14 | **Comptabilité (part 2)** | Balance, lettrage, TVA, rapprochement bancaire, DSF |
| S15–S16 | **Frontend shell** | Layout principal, navigation, dashboard, vues liste/formulaire |

#### Phase 2 — Modules complémentaires (S17–S26)

| Semaine | Module | Fonctionnalités |
|---------|--------|----------------|
| S17–S18 | **Achats** | Demandes d'achat, BC fournisseurs, réceptions, rapprochement |
| S19–S20 | **Stocks** | Entrepôts, mouvements, inventaires, valorisation CUMP |
| S21–S22 | **RH & Paie** | Employés, contrats, congés, bulletins de paie, CNPS |
| S23–S24 | **CRM** | Leads, opportunités, pipeline, activités |
| S25–S26 | **Projets + Reporting** | Projets, tâches, feuilles de temps, tableaux de bord |

#### Phase 3 — QA & Optimisation (S27–S30)

| Semaine | Activités |
|---------|-----------|
| S27–S28 | Tests d'intégration end-to-end, correction bugs critiques, tests de charge |
| S29–S30 | Optimisation performance, caching Redis, indexes DB, documentation API |

#### Phase 4 — Beta (S31–S34)

| Semaine | Activités |
|---------|-----------|
| S31–S32 | Déploiement beta fermée (5–10 entreprises pilotes), formation utilisateurs |
| S33–S34 | Collecte retours, corrections, ajustements UX, finalisation documentation |

#### Phase 5 — Lancement (S35–S36)

| Semaine | Activités |
|---------|-----------|
| S35 | Déploiement production, mise en place monitoring, support niveau 1 |
| S36 | Communication de lancement, onboarding premiers clients payants |

### 14.3 Équipe recommandée

| Rôle | Nombre | Phase d'intervention |
|------|--------|---------------------|
| **Tech Lead / Architecte** | 1 | Phases 0–5 |
| **Développeur Backend Senior** | 2 | Phases 0–4 |
| **Développeur Frontend Senior** | 1 | Phases 1–4 |
| **Développeur Frontend Junior** | 1 | Phases 2–4 |
| **Expert Comptabilité OHADA** | 1 (consultant) | Phases 1–3 |
| **Designer UI/UX** | 1 | Phases 0–2 |
| **QA Engineer** | 1 | Phases 2–4 |
| **DevOps** | 1 (temps partiel) | Phases 0, 3–5 |
| **Product Owner** | 1 | Phases 0–5 |

---

## 15. LIVRABLES ATTENDUS

### 15.1 Livrables par phase

| Phase | Livrables |
|-------|-----------|
| **Phase 0** | Repository configuré, CI/CD opérationnel, Docker fonctionnel, noyau avec auth, document d'architecture détaillé |
| **Phase 1** | Modules Ventes + Comptabilité fonctionnels, frontend shell avec navigation, API documentée (Swagger), tests unitaires (>70% coverage) |
| **Phase 2** | Modules Achats + Stocks + RH + CRM + Projets + Reporting, intégration inter-modules opérationnelle |
| **Phase 3** | Rapport de tests de charge, documentation technique complète, guide utilisateur v1 |
| **Phase 4** | Corrections post-beta, rapport de retours utilisateurs, release candidate v1.0-rc |
| **Phase 5** | Version v1.0 déployée en production, documentation de mise en production, support opérationnel |

### 15.2 Livrables globaux

| # | Livrable | Format |
|---|----------|--------|
| L-01 | **Code source complet** | Repository Git (GitHub/GitLab) |
| L-02 | **Images Docker** | Dockerfile + docker-compose |
| L-03 | **Documentation API** | OpenAPI 3.0 (auto-générée) |
| L-04 | **Guide développeur** | Markdown / MkDocs |
| L-05 | **Guide utilisateur** | PDF + Wiki en ligne |
| L-06 | **Jeux de données de test** | SQL fixtures + factories |
| L-07 | **Plan comptable OHADA pré-configuré** | Données seed |
| L-08 | **Barèmes fiscaux camerounais** | Données seed (TVA, IS, IRPP, CNPS) |
| L-09 | **Templates de documents** | Facture, devis, bulletin de paie, DSF (HTML/PDF) |
| L-10 | **Tests automatisés** | pytest + fixtures (>70% coverage) |
| L-11 | **Runbook de déploiement** | Markdown |
| L-12 | **Rapport de performance** | Benchmark résultats |

---

## 16. RISQUES ET CONTRAINTES

### 16.1 Matrice des risques

| # | Risque | Probabilité | Impact | Score | Mitigation |
|---|--------|------------|--------|-------|------------|
| R-01 | **Complexité du module comptabilité OHADA** — Les règles comptables sont nombreuses et les formats DSF sont stricts | Élevée | Critique | 🔴 | Impliquer un expert-comptable OHADA dès la Phase 0. Développer des tests de non-régression sur les calculs fiscaux. Valider la DSF générée avec un cabinet comptable partenaire |
| R-02 | **Évolutions fiscales fréquentes** — La Loi de Finances change annuellement au Cameroun | Élevée | Élevé | 🔴 | Externaliser les barèmes fiscaux dans des fichiers de configuration (pas en dur dans le code). Prévoir un cycle de mise à jour annuel post-Loi de Finances (janvier) |
| R-03 | **Instabilité de la connexion Internet** — Impacte l'UX et la disponibilité | Élevée | Moyen | 🟠 | PWA avec mode offline, synchronisation progressive, optimisation taille des payloads |
| R-04 | **Recrutement de développeurs qualifiés** — Pool limité de développeurs Python/React seniors au Cameroun | Moyenne | Élevé | 🟠 | Formation interne, pair programming, travail en remote avec diaspora, documentation extensive |
| R-05 | **Résistance au changement** — PME habituées à Excel ou aux outils manuels | Moyenne | Moyen | 🟠 | UX ultra-simple, onboarding guidé, formation gratuite, accompagnement terrain |
| R-06 | **Concurrence Odoo/ERPNext** — Solutions open-source établies | Moyenne | Moyen | 🟠 | Différenciation par la conformité native camerounaise, le support local, la simplicité |
| R-07 | **Sécurité des données** — Risque de fuite de données financières sensibles | Faible | Critique | 🟠 | Audit de sécurité externe, chiffrement, OWASP Top 10, tests de pénétration annuels |
| R-08 | **Scalabilité du monolithe** — Au-delà de 1 000 utilisateurs simultanés | Faible | Moyen | 🟡 | Architecture modulaire permettant l'extraction future de services, monitoring proactif |
| R-09 | **Dépendance à l'infrastructure électrique** — Coupures fréquentes au Cameroun | Élevée | Moyen | 🟠 | Hébergement cloud avec UPS/générateur, mode offline, auto-save |
| R-10 | **Dépassement de planning** — Complexité sous-estimée de certains modules | Moyenne | Élevé | 🟠 | Planning avec 15 % de marge, MVP strict, priorisation P0/P1/P2, sprints de 2 semaines |

### 16.2 Contraintes identifiées

| # | Contrainte | Type | Impact |
|---|-----------|------|--------|
| C-01 | Conformité OHADA/SYSCOHADA révisé obligatoire | Réglementaire | Effort comptabilité significatif |
| C-02 | DSF télédéclarable sur impots.cm | Réglementaire | Format d'export contraint |
| C-03 | Cotisations CNPS selon barèmes en vigueur | Réglementaire | Mise à jour annuelle possible |
| C-04 | Bilinguisme français/anglais obligatoire | Fonctionnel | i18n dès le départ |
| C-05 | Budget d'hébergement limité pour les PME | Business | Architecture frugale requise |
| C-06 | Bande passante limitée (1–5 Mbps) dans certaines zones | Infrastructure | Optimisation poids des pages |

---

## 17. VISION LONG TERME

### 17.1 Feuille de route stratégique

```
    2026                    2027                    2028                    2029
    ┌───────────────────┐   ┌───────────────────┐   ┌───────────────────┐   ┌───────────────┐
    │  V1.0 — MVP       │   │  V2.0 — Enterprise│   │  V3.0 — Platform  │   │  V4.0 — AI    │
    │                   │   │                   │   │                   │   │               │
    │ • Core modules    │   │ • Multi-tenant    │   │ • Marketplace     │   │ • IA prédic-  │
    │ • Cameroun only   │   │   SaaS            │   │   de modules      │   │   tive        │
    │ • Single-tenant   │   │ • Production/MRP  │   │ • API publique    │   │ • Chatbot     │
    │ • On-premise +    │   │ • POS             │   │ • SDK développeur │   │   assistant   │
    │   cloud simple    │   │ • E-commerce      │   │ • 6+ pays CEMAC   │   │ • OCR factures│
    │                   │   │ • 3 pays CEMAC    │   │ • Mobile natif    │   │ • Analytics   │
    │                   │   │ • Mobile PWA+     │   │                   │   │   avancé      │
    └───────────────────┘   └───────────────────┘   └───────────────────┘   └───────────────┘
```

### 17.2 Évolution vers le modèle SaaS Multi-Tenant

**Architecture multi-tenant visée (V2.0) :**

| Stratégie | Description | Quand |
|-----------|-------------|-------|
| **Schema-per-tenant** | Chaque client a son propre schema PostgreSQL dans la même base | Phase 2.0 |
| **Shared database, shared schema** | Toutes les données dans les mêmes tables avec `tenant_id` | Option pour petits clients |
| **Database-per-tenant** | Base dédiée par client (grands comptes) | Clients premium |

Le middleware `tenant.py` dans le noyau résout le tenant à partir du sous-domaine (ex. `camBuild.solixerp.com`) et configure automatiquement le schema PostgreSQL pour la session.

### 17.3 Internationalisation

| Marché | Spécificités | Calendrier |
|--------|-------------|-----------|
| **Cameroun** | SYSCOHADA, CGI camerounais, CNPS, FCFA (XAF) | V1.0 |
| **Gabon** | SYSCOHADA, CNAMGS (sécu. sociale), FCFA (XAF) | V2.0 |
| **Congo-Brazzaville** | SYSCOHADA, CNSS, FCFA (XAF) | V2.0 |
| **Côte d'Ivoire** | SYSCOHADA, CNPS-CI, FCFA (XOF — zone UEMOA) | V2.5 |
| **Sénégal** | SYSCOHADA, CSS, FCFA (XOF) | V3.0 |
| **RDC** | SYSCOHADA, INSS, Franc congolais (CDF) | V3.0 |

La stratégie repose sur un **« localization pack »** par pays : plan comptable, barèmes fiscaux, cotisations sociales, formats légaux. Ces packs sont des modules installables dans le répertoire `custom/` ou `enterprise/`.

### 17.4 Marketplace de modules

**Concept :** Un marketplace en ligne (type « App Store ») où des développeurs tiers peuvent publier des modules complémentaires pour SolixERP.

| Catégorie | Exemples de modules |
|-----------|-------------------|
| **Sectoriel** | BTP avancé (métrés, DQE), Restaurant (gestion tables), Hôtellerie |
| **Intégrations** | Mobile Money (MTN MoMo, Orange Money), WhatsApp Business, SMS API |
| **Reporting** | BI Dashboard avancé, exports spéciaux DGI |
| **Productivité** | Signature électronique, OCR factures, Calendrier partagé |

**Modèle :** Commission de 30 % sur les ventes de modules tiers (modèle Shopify/Odoo).

---

## 18. STRATÉGIE DE MONÉTISATION

### 18.1 Modèle de pricing

Il existe un virage marqué vers les solutions ERP cloud, motivé par le besoin de scalabilité, de coût-efficacité et d'accessibilité à distance, particulièrement attractif pour les PME cherchant des solutions flexibles et abordables. SolixERP adopte un modèle **freemium + abonnement** :

| Plan | Cible | Prix/mois | Inclus |
|------|-------|-----------|--------|
| **SolixERP Free** | Micro-entreprises, freelances | **Gratuit** | 1 utilisateur, Ventes + Comptabilité de base, 1 société |
| **SolixERP Starter** | TPE (1–5 employés) | **15 000 FCFA** (~23 €) | 3 utilisateurs, Ventes + Achats + Comptabilité + Stocks, 1 société |
| **SolixERP Pro** | PME (5–50 employés) | **50 000 FCFA** (~76 €) | 15 utilisateurs, Tous les modules de base, RH/Paie, 2 sociétés |
| **SolixERP Enterprise** | ETI (50+ employés) | **150 000 FCFA** (~229 €) | Utilisateurs illimités, Modules enterprise, Multi-société, Support prioritaire |
| **SolixERP On-Premise** | Grandes entreprises | **Sur devis** | Licence perpétuelle + maintenance annuelle (20 % du prix licence) |

### 18.2 Sources de revenus additionnelles

| Source | Description | Marge estimée |
|--------|-------------|--------------|
| **Abonnements SaaS** | Revenus récurrents mensuels (MRR) | 80–90 % |
| **Modules premium (Enterprise)** | Production, POS, E-commerce, BI | 90 % |
| **Services d'implémentation** | Configuration, migration de données, personnalisation | 40–60 % |
| **Formation** | En ligne et en présentiel | 70 % |
| **Support premium** | SLA garanti, support téléphonique | 80 % |
| **Commission marketplace** | 30 % sur modules tiers | 100 % (net) |
| **API / Intégrations** | Accès API avancé (webhooks, volume élevé) | 90 % |
| **Hébergement géré** | Offre cloud tout-inclus (infra + application) | 50–60 % |

### 18.3 Projections financières simplifiées

| Indicateur | M6 | M12 | M18 | M24 |
|-----------|-----|------|------|------|
| **Clients Free** | 50 | 200 | 500 | 1 000 |
| **Clients Starter** | 10 | 40 | 80 | 150 |
| **Clients Pro** | 3 | 15 | 35 | 60 |
| **Clients Enterprise** | 0 | 3 | 8 | 15 |
| **MRR (FCFA)** | 300 000 | 3 200 000 | 8 150 000 | 15 250 000 |
| **ARR (FCFA)** | 3,6 M | 38,4 M | 97,8 M | 183 M |
| **Services (annuel)** | 1 M | 10 M | 25 M | 45 M |

**Breakeven estimé :** Mois 20–24 (avec une équipe de 10 personnes et des coûts d'infrastructure cloud de ~2M FCFA/mois).

### 18.4 Stratégie de pénétration marché

1. **Phase Seed (M1–M6)** : Offre gratuite pour les premiers adoptants, partenariats avec des cabinets comptables camerounais, présence dans les incubateurs tech (ActivSpaces, Silicon Mountain)
2. **Phase Growth (M7–M18)** : Marketing digital ciblé (Facebook/LinkedIn Cameroun), programme de parrainage, webinaires gratuits sur la fiscalité OHADA, partenariats CGA (Centres de Gestion Agréés)
3. **Phase Scale (M19–M36)** : Expansion CEMAC, levée de fonds (seed/Series A), développement de l'écosystème marketplace

---

## ANNEXES

### Annexe A — Glossaire

| Terme | Définition |
|-------|------------|
| **OHADA** | Organisation pour l'Harmonisation en Afrique du Droit des Affaires |
| **SYSCOHADA** | Système Comptable OHADA — référentiel comptable commun |
| **DSF** | Déclaration Statistique et Fiscale — déclaration annuelle obligatoire |
| **CNPS** | Caisse Nationale de Prévoyance Sociale (Cameroun) |
| **NIU** | Numéro d'Identifiant Unique (identifiant fiscal) |
| **CAC** | Centimes Additionnels Communaux (10 % sur TVA, IS, IRPP) |
| **IGS** | Impôt Général Synthétique (régime forfaitaire) |
| **CEMAC** | Communauté Économique et Monétaire de l'Afrique Centrale |
| **FCFA (XAF)** | Franc CFA d'Afrique Centrale |
| **RBAC** | Role-Based Access Control |
| **CUMP** | Coût Unitaire Moyen Pondéré |
| **TAFIRE** | Tableau Financier des Ressources et Emplois |
| **DGI** | Direction Générale des Impôts |

### Annexe B — Références réglementaires

- Code Général des Impôts du Cameroun (édition 2024)
- Loi de Finances 2025 (Loi n° 2024/013 du 23 décembre 2024)
- Acte Uniforme OHADA relatif au droit comptable (révisé 2017)
- Code du Travail camerounais (Loi n° 92/007 du 14 août 1992)
- Décret n° 2016/072 du 15 février 2016 (cotisations CNPS)
- Convention collective nationale applicable au secteur d'activité

---

**Document préparé par :** Équipe SolixERP — Architecture & Produit
**Date de dernière mise à jour :** 27 mars 2026
**Prochaine révision prévue :** À l'issue de la Phase 0

---

*Ce cahier des charges est un document vivant. Il sera enrichi et affiné au fur et à mesure de l'avancement du projet, en concertation avec l'équipe technique, les experts métier et les parties prenantes.*

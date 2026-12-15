# Clinic Operations Analytics

An end-to-end business intelligence portfolio project exploring appointment attendance, potential revenue loss and reminder performance across five fictional healthcare clinics. The project follows a practical workflow: define business questions, generate relational data, investigate with SQL, audit data quality, build a semantic model and present interactive Power BI reports.

**All data are synthetic.** No real patient records are used. Results demonstrate analytical methods rather than actual clinic performance.

## Dashboard preview

### Executive Overview

Six operational KPIs, clinic and specialty comparisons, appointment status distribution, monthly no-show trends, and interactive clinic, specialty and date filters.

![Executive Overview](screenshots/01_executive_overview.png)

### Reminder Performance

Comparison of no-show rates and potential revenue loss by reminder status, alongside channel-level attendance and delivery-failure metrics.

![Reminder Performance](screenshots/02_reminder_performance.png)

[Download the Power BI report (.pbix)](powerbi/Clinic_Operations_Analytics.pbix) · [Report theme](powerbi/Clinic_Analytics_Theme.json)

## Business results

| KPI | Overall result |
| --- | ---: |
| Recorded appointments | 15,000 |
| No-shows | 2,002 |
| No-show rate | 13.35% |
| Potential lost gross revenue | €111,675 |
| Reminder coverage (recorded attempts) | 80.00% |
| Reminder failure rate (among attempts) | 8.27% |

### Key findings and recommended investigations

- **Clinic performance:** Central Medical has the highest observed no-show rate (19.52%), compared with 7.98% at Horizon Clinic. The difference warrants further investigation; reminder coverage alone does not explain it.
- **Financial exposure:** Dentistry (€80 per appointment) accounts for €31,840 in potential lost gross revenue, about 28.5% of the total. Prioritize financial exposure as well as attendance rates.
- **Reminder performance:** Appointments with failed attempts (19.46%) or no reminder record (18.97%) show higher no-show rates than those with recorded delivery (11.13%). Investigate coverage gaps and technical failures before changing communication channels.
- **Clinic deep dive:** Central Medical still shows a higher no-show rate after recorded delivery (16.97% versus 9.72% in the other clinics combined). Investigate case mix, scheduling patterns and booking lead times. No causal effect or optimal channel is established.

Detailed SQL findings: [Analyses 01–03](docs/FINDINGS.md) and [Analyses 04–06](docs/FINDINGS_04_06.md).

## Data quality and reporting decisions

The SQL audit included 13 structural and temporal checks. Twelve returned zero issues; one identified **621 overlapping pairs of completed appointments**, involving **1,139 distinct appointments (10.17% of completed appointments)**.

The original data were retained. Actual staff utilization, available capacity and verified idle time were excluded from the report because planned duration and scheduling records do not establish actual resource use. See the [audit and limitations](docs/DATA_QUALITY.md).

Other important limitations:

- No-show rates use all recorded appointments in the relevant population, including cancellations and reschedules. This is a descriptive denominator, not an attendance-eligible rate.
- Fee totals estimate potential lost gross revenue, not actual financial loss, profit or guaranteed recoverable income.
- Recorded delivery does not establish message readership or independently verify delivery; actual delivery timestamps and provider evidence are unavailable.
- Specialty and appointment price are linked by the synthetic design; their effects cannot be separated in this dataset.
- The synthetic generator deliberately varies risk by clinic and reminder-related factors. Associations are not evidence of real-world causality.

## Data architecture

```text
PostgreSQL 17 (Docker)
    ├── SQL / DBeaver: exploration, investigation, quality audit
    └── Power BI Desktop (Import)
        ├── Power Query: select fields and prepare tables
        ├── Relational semantic model
        ├── DAX: calculated column and measures
        └── Interactive report: two pages
```

The dataset contains 15,000 appointments, 12,000 reminder attempts, 2,000 patients, 25 professionals, five clinics and five specialties. The schema includes primary and foreign keys, value constraints and a unique reminder per appointment. The Power BI model relates clinics and specialties to professionals, professionals and patients to appointments, and appointments to reminders.

## Reproduce locally

Requirements: Docker with Compose, Git, Power BI Desktop on Windows (for the report), and optionally DBeaver for SQL exploration.

From PowerShell in a fresh clone:

```powershell
git clone https://github.com/juganstar/clinic-operations-analytics.git
cd clinic-operations-analytics
Copy-Item .env.example .env
notepad .env
```

Set a local database password in `.env` before proceeding. Keep this file private.

```powershell
docker compose up -d
docker compose ps
```

Once PostgreSQL is healthy, initialize a **fresh, empty database**. Run the schema and seed only once; the seed rejects non-empty tables.

```powershell
Get-Content database/schema.sql -Raw | docker exec -i clinic-analytics-db psql -v ON_ERROR_STOP=1 -U analytics_user -d clinic_analytics
Get-Content database/seed.sql -Raw | docker exec -i clinic-analytics-db psql -v ON_ERROR_STOP=1 -U analytics_user -d clinic_analytics
```

Connect DBeaver or Power BI to `localhost:5433`, database `clinic_analytics`, user `analytics_user`, and your local password. In Power BI, open the included PBIX file. The imported data can be explored without refreshing the database; a refresh requires the local database and valid credentials.

## Repository guide

| Path | Contents |
| --- | --- |
| `database/` | PostgreSQL schema and synthetic seed script |
| `sql/` | Business investigation and data quality SQL |
| `data/processed/` | Exported aggregate analysis results |
| `docs/` | Business requirements, data dictionary, findings and audit |
| `powerbi/` | Interactive Power BI report and theme |
| `screenshots/` | Report page previews |

## Status and author

Version 1.0 — portfolio demonstration with a two-page Power BI Desktop report, SQL analysis and documented data quality limitations. An interactive hosted Power BI service report is not included.

**Valdemar Santos**

# HerdGuard: Smarter Herd Monitoring. Earlier Health Signals.

## In plain words
A dairy farm records how much milk each cow gives every day (and sometimes how much she chews and moves).
When a cow starts getting an udder infection (mastitis), those numbers often shift a little **before** anyone notices.
HerdGuard (1) learns each cow's own normal, (2) compares her with that normal every day, and (3) raises a warning with a
plain explanation when she looks unusual, so a farmer or vet can check her early. It never diagnoses; a warning means
"please check this cow". New in the app: a welcome screen with a one-click demo herd, a built-in guide (the `?` button),
and animated, easier-to-read dashboards.

Herd-level mastitis **signal discovery** from dairy records. HerdGuard learns each cow's own
production and behaviour baseline and flags unusual deviations for veterinary review.

> **An anomaly is not a diagnosis.** HerdGuard produces *potential health warnings* that *require
> veterinary investigation*. Only verified diagnosis records are treated as confirmed cases.

> **Data status.** This build ships with and was tested on a **synthetic** dataset. All metrics on it are
> labelled synthetic and are **not real-world performance**. No real dataset has been imported yet
> (see `DATASET_SOURCES.md`).

## Features
- CSV import with column mapping, validation, duplicate/missing/outlier reporting and provenance (real vs synthetic).
- Past-only individual baselines (rolling median/SD of the animal's own previous observations).
- Isolation Forest (primary), One-Class SVM (comparison), K-Means (exploratory only).
- Chronological train/validation/test split, leakage tests, known-animal and unseen-animal evaluation.
- Alert engine: 4 severities, deduplicated episodes, acknowledge/resolve/notes/history, explanations.
- Herd-level aggregation with configurable thresholds and contributing animals.
- Dashboard: Overview, Herd Monitoring, Individual Animals, Early Warnings, Analytics, Dataset Explorer, Model Performance, Settings.

## Setup (Windows 10/11, PowerShell or cmd)
Prerequisites: Python 3.11+ (`py --version`), Node.js 20+ (`node --version`), Git.

```
:: Backend
cd herdguard\backend
py -3 -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy ..\.env.example .env
uvicorn app.main:app --reload --port 8000

:: Frontend (new terminal)
cd herdguard\frontend
npm install
copy .env.example .env
npm run dev
```
Or, after the first install, double-click `start_herdguard.bat`. The database (SQLite, `backend\herdguard.db`)
is created automatically on first start. API docs: http://localhost:8000/docs. UI: http://localhost:5173.
> The Windows commands and `.bat` file were written but **not executed on Windows**. The same steps were run on Linux
> (use `source .venv/bin/activate` there).

## Demonstration workflow
1. Start backend and frontend. 2. Open **Dataset Explorer** and click *Load synthetic demo dataset* (about 10 s;
imports, trains Isolation Forest and One-Class SVM, scores and generates alerts). 3. **Overview** and **Herd Monitoring**.
4. Open an animal profile (baseline band, anomaly score, alert timeline, diagnosis markers). 5. **Early Warnings**:
read an explanation, acknowledge, add a note, resolve. 6. **Analytics** for herd signals, lead time, false alarms.
7. **Model Performance** for metrics, model comparison and unseen-animal results.

To use your own data: Dataset Explorer, upload a daily per-animal CSV (animal ID, date, milk yield; optional rumination,
activity, conductivity), map columns, choose *Real farm data*, optionally attach a diagnosis CSV
(`animal_id`, `diagnosis_date`), then train on **Model Performance**. Per-milking data must be aggregated to daily totals first.

## Tests
```
cd backend && .venv\Scripts\activate && python -m pytest -q      :: 38 tests
cd frontend && npm test -- --run                                  :: 13 tests
```
Last recorded results (Linux): backend 38 passed; frontend 13 passed; frontend type-check and production build succeed.

## Method (summary)
- **Features** (only for variables present): per-variable z-score, % deviation and baseline from the previous 28 observations
  (minimum 7), 3/7/14-observation rolling means, rolling SD, % change, missingness flags, consecutive abnormal count.
  Windows count observations, not calendar days, so gaps stretch them.
- **Leakage controls**: baselines exclude the current value; features at day *t* use data up to *t* (tested by altering the future);
  imputer, scaler, model and flag threshold are fitted on the training period only; diagnoses are never features; splits are by date.
  The unseen-animal mode additionally keeps train and test animals disjoint.
- **Model flag**: anomaly score above the training-period quantile `1 - contamination`. Scores are not probabilities.
- **Severity**: Normal (not flagged); Monitor (flagged); Warning (flagged and either 2+ consecutive flags or 2+ variables with |z| >= 2);
  High Priority (flagged and either 3+ consecutive flags, or 2+ abnormal variables with yield >= 20% below baseline).
- **Alert deduplication**: one alert per episode; repeat flags within 3 days extend it (and may escalate severity);
  reruns are idempotent; resolved alerts are never reopened or extended. Retraining removes untouched open alerts from earlier runs.
- **Animal status** on dashboards is the worst severity in the trailing 7 days of data.
- **Evaluation definitions**: pre-diagnosis window = 7 days before a diagnosis (setting); an event is *detected* if a flag falls in it;
  *lead time* = diagnosis date minus first flagged day in the window; flags on or after the diagnosis are never early detections
  (episodes starting within 7 days after diagnosis are ignored, not counted as false alarms); *precision* = true-positive episodes /
  (true-positive + false-alarm episodes); *detection rate* = recall = detected / evaluable events; *false alarms per herd-month* =
  false-alarm episodes / (test-period days / 30.4375). Without diagnosis events these metrics are shown as unavailable.
- **Herd signal**: >= 15% of monitored animals (and >= 3) flagged within a 3-day window (all configurable in Settings).
  It lists contributing animals and features and is explicitly *not* labelled an outbreak.

## Actual results on SYNTHETIC data (seed 42; 60 animals; test period only; 3 evaluable events)
| | Precision | Recall | False alarms / herd-month | Median lead |
|---|---|---|---|---|
| Isolation Forest, model flags | 0.04 | 0.67 | 33.6 | 1 day |
| Isolation Forest + alert rules (Warning+) | 0.09 | 0.67 | 12.7 | 1 day |
| Plain z-score rule (no ML) | 0.01 | 1.00 | 295.5 | 7 days |
| Unseen animals, alert rules (2 events) | 0.20 | 0.50 | 2.5 | n/a |

With 2-3 events these numbers show the pipeline works, not that the model is accurate. The alert rules cut false alarms
by about 60% versus raw flags, and the ML model has far fewer false alarms than the plain rule but warns later.
Re-run with `backend\.venv\Scripts\python scripts\run_experiment.py`.

## API
`GET /api/health` · `GET /api/dashboard/summary` · `GET /api/herd/animals` · `GET /api/herd/trends` · `GET /api/animals/{id}` ·
`GET /api/animals/{id}/history` · `GET /api/alerts` · `GET|PATCH /api/alerts/{id}` · `GET /api/analytics/herd` ·
`GET /api/analytics/clusters` · `GET /api/models/performance` · `POST /api/models/train` · `POST /api/models/predict` ·
`POST /api/datasets/preview|upload|demo` · `GET /api/datasets` · `GET /api/herds` · `GET|PUT /api/settings`. Interactive docs at `/docs`.

## Security notes
CSV uploads: `.csv` only, content-type allow-list, size limit (`MAX_UPLOAD_MB`), binary check, sanitised file name, parsed in memory
(never written to disk or executed). CORS limited to `CORS_ORIGINS`. Unhandled errors return a generic message; details go to logs.
No authentication in this local version (the `Local user` badge is a label, not a login). Model files use joblib (pickle):
only load model files created by your own installation.

## Known limitations
- No real dataset imported; all performance numbers are synthetic and based on very few events.
- Synthetic events are injected as simple ramps, so they flatter detection; real mastitis is messier.
- The model flags unusual days in both directions (high or low); recall of early signs is weak (median lead 1 day).
- Single-quarter and per-milking data, SCC and treatment records are not modelled.
- Training is synchronous (a few seconds on the demo; larger data will block the request).
- Windows setup unverified; no browser end-to-end tests; no authentication; no migrations (tables are created on start).

## Future improvements
Import a real dataset (see `DATASET_SOURCES.md`); background training jobs; Alembic migrations; authentication; calendar-day windows;
lactation-stage adjustment; direction-aware scoring; SCC and treatment data; browser e2e tests.

## Troubleshooting
- *UI shows "API offline"*: start the backend on port 8000 or set `VITE_API_URL` in `frontend\.env`.
- *CORS error*: add your frontend origin to `CORS_ORIGINS` in `backend\.env`.
- *"Import a dataset before training"*: load the demo or upload a CSV first.
- *Training needs at least 60 distinct days* of data.
- *`py` not found*: install Python from python.org and tick "Add to PATH".

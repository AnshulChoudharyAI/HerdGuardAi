# DATASET_SOURCES.md

Status: **Phase 1 research. No real dataset has been downloaded or inspected yet.**
Anything marked `NOT VERIFIED` was not confirmed and must be checked before use.
Nothing below was fabricated: fields come from search-result text on 2026-11-16.

## Summary of findings

I found several published studies that describe suitable data (individual cows,
daily yield, rumination, activity, dated clinical mastitis). In every case where
I could determine access, the data is **available from the authors on request**,
not as an open download. The only Zenodo record found is an explicitly
**synthetic** demo dataset. No openly downloadable real dataset meeting all
requirements was verified.

Platform checks done: Zenodo (search), Mendeley Data (search), figshare (search
mention), Kaggle and UCI (searched; no relevant mastitis time-series found).

## Candidate datasets (NOT downloaded, NOT inspected)

| # | Study / source | What it reports | Access | Licence |
|---|----------------|-----------------|--------|---------|
| C1 | Tian et al., *Animals* 2024, 14(3):427, doi via mdpi.com/2076-2615/14/3/427 | Weekly records, 587 mastitic + 3031 healthy cows, 685 events, Jan 2020 - Jun 2022, five farms NE China. Yield, activity, rumination, milk EC | On request from corresponding author | NOT VERIFIED |
| C2 | *Animals* 2026, 16(2):204, doi.org/10.3390/ani16020204 | 255,772 records, 68 mastitic + 154 healthy cows. Yield, activity, rumination, EC | NOT VERIFIED | NOT VERIFIED |
| C3 | Korean milk-yield indexing study, PMC13740642 | 121,692 daily yield records, 555 Holstein cows, 4 farms, mastitis events (clot filter / CMT / visual). Yield only | NOT VERIFIED | NOT VERIFIED |
| C4 | Marcondes et al., PMC11624389 (CC BY article) | 885,759 daily test records, 3,508 cows, 3,473 mastitis cases, 11 farms | NOT VERIFIED (article CC BY; data licence not confirmed) | Article CC BY; data NOT VERIFIED |
| C5 | Czech feeding-to-rumination study, *Cogent Food & Agriculture* (tandfonline 10.1080/23311932.2026.2629620) | 656 cows, 2016-2019, feeding + rumination, mastitis | "Related Research Data" on figshare is listed, but data statement says on request | NOT VERIFIED |
| C6 | Gigacow (SLU, Sweden), via Edinburgh poster | Daily yield + online SCC, 1,052 cows, 6 AMS farms | NOT VERIFIED | Poster CC BY; data NOT VERIFIED |

Next action: check each for a real repository link and licence. If one is only
on request, I can draft a data-request email for you to send.


## M1. Mendeley Data: "Data for: Clinical Mastitis in Cows based on Udder Parameter using Internet of Things (IoT)"  (SELECTED BY USER)
- Source: https://data.mendeley.com/datasets/kbvcdw5b4m/2
- DOI: 10.17632/kbvcdw5b4m.2 | Version 2 | Published 20 November 2020
- Contributors: Ankitha K, Manjaiah D H, Kartik M
- Licence: CC BY 4.0 (verified on the dataset page). Attribution required.
- Described columns (from the page text; actual file NOT yet inspected): Cow_ID, Day, Breed,
  months after giving birth, previous mastitis occurrence, udder size readings from four flex sensors
  (inhale/exhale limits per quarter), cow temperature, udder hardness (switch input), pain/swelling,
  milk-quality flag (0 normal, 1 abnormal), class label (0 normal, 1 mastitis).
- Record count, missing values, file format: NOT VERIFIED (sandbox cannot reach data.mendeley.com;
  file must be downloaded manually into data/raw/).
- KNOWN MISMATCH with HerdGuard core inputs: no milk yield, rumination, or activity are described, and the label is a
  per-row class (0/1), not a diagnosis DATE. Consequences: yield-based baselines and
  lead-time metrics cannot be computed from this dataset. Whether "Day" is a calendar date or a
  per-cow day index is unknown until the file is inspected.
- Possible use after inspection: udder temperature / flex-sensor readings as the monitored
  signals, with row-level labels for classification-style evaluation only.

## Verified-to-exist but unsuitable for real-world evaluation

### Z1. "Dummy Dataset - Milking Robot Records" (AgriFoodTEF Data Space)
- Source: https://zenodo.org/records/17017745
- Described by its own page as **generated for demonstration and not real farm data**.
- Per-milking columns include cow id, milk_yield_kg, somatic_cell_count,
  conductivity_avg, temperature_milk, rumination_min, activity_level,
  body_weight, feed_intake_robot (full list not yet inspected).
- Licence, record count, missing values: NOT VERIFIED.
- Use: schema reference only. It is synthetic and has no verified mastitis labels.
  Must never be reported as real-world performance.

## Not suitable
- Kaggle cow-image dataset (lawrencejembere): images + 305-day yield, no time series.
- Mendeley mvmp258dsh: farm questionnaire + cooperative lab SCC; no per-cow daily series.

## Fallback plan
Until a real dataset is obtained: HerdGuard ships a **synthetic generator**.
All synthetic rows carry `source = "synthetic"` and are labelled in the UI.
Metrics on synthetic data are marked "synthetic - not real-world performance".
Real data is imported through the CSV upload with column mapping.

## Template for each imported dataset
Name, source URL, licence, citation, columns, record count, missing values,
quality issues, preprocessing, integration notes, limitations.

## S1. HerdGuard synthetic demonstration dataset (generated, NOT real)
- Source: `backend/ml/synthetic.py`, reproducible with seed 42 (`python scripts/make_sample_data.py`).
- Files: `data/sample/SYNTHETIC_production.csv` (14,400 rows, 60 animals, 240 days), `data/sample/SYNTHETIC_diagnoses.csv` (17 events).
- Columns: animal_id, date, milk_yield, rumination_min, activity, conductivity, source ("synthetic").
- Missing values: ~1% per variable injected at random.
- Mastitis-like events: 1-4 days before a diagnosis date, yield and rumination fall and conductivity rises; recovery follows.
  The generator defines the ground truth, so metrics on this data are NOT real-world performance.
- Provenance: stored with `source_type = synthetic`; the UI shows a banner on every page that uses it.
- Licence: none needed (generated by this project).

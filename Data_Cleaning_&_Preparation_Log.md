# Data Cleaning & Preparation Log

## 1. Project Overview

**Project:** US Airline Performance Analysis – 2025  
**Dataset:** US Flight Delays 2025 – BTS On-Time Performance  
**Tools:** Google BigQuery (SQL)  
**SQL Dialect:** GoogleSQL

This document records the data cleaning and preparation activities performed before conducting exploratory data analysis (EDA).

The objective was to prepare a reliable analytical dataset while preserving valid source information and avoiding unnecessary data modifications.

### BigQuery Tables

| Table | Description |
|---|---|
| `flights_raw` | Original dataset imported from Kaggle |
| `flights_cleaned` | Initial working copy of the raw dataset |
| `flights_cleaned_v2` | Prepared dataset with an additional `FlightStatus` column |

**Final analytical table:**

`projectmodule3-494603.airline_analysis.flights_cleaned_v2`

---

## 2. Data Preparation Activities

### 2.1 Create a Working Copy

Created a separate table from the original dataset to preserve the raw data.

```sql
CREATE TABLE `projectmodule3-494603.airline_analysis.flights_cleaned` AS
SELECT *
FROM `projectmodule3-494603.airline_analysis.flights_raw`;
```

**Result:**
- Original records preserved in `flights_raw`.
- Created `flights_cleaned` as the working table.
- Total records: 7,001,619.
- Original columns: 40.

**Decision:** The original raw table was retained without modification.

### 2.2 Data Type Assessment

Reviewed the column data types to determine whether any changes were necessary for analysis.

**Findings and decisions:**
- Most columns already had suitable data types.
- `Cancelled` and `Diverted` were stored as `FLOAT64`, although they represent binary values (0 and 1).
- `Flight_Number_Reporting_Airline` was stored as `INT64`, which was acceptable.
- No data type conversion was required at this stage.

**Decision:** Retained the original data types because they were sufficient for the planned SQL analysis.

### 2.3 Text Standardization

Reviewed the following categorical columns for inconsistent text formatting:

- `Reporting_Airline`
- `Origin`
- `Dest`
- `OriginState`
- `DestState`
- `CancellationCode`

Checks included:
- Leading and trailing whitespace.
- Lowercase characters.
- Empty strings.

**Findings:**
- No leading or trailing whitespace was detected.
- No lowercase inconsistencies were detected.
- No empty strings were detected.

**Decision:** No `TRIM()` or `UPPER()` transformation was required.

### 2.4 Categorical Value Validation

Reviewed categorical values to identify unexpected codes and inconsistencies.

**Airline codes**

- Identified 14 unique airline codes.
- Values were consistent with the dataset's airline records.

**Airport codes**

- Identified 352 unique origin airport codes and 352 unique destination airport codes.
- All airport codes contained three characters.
- The code `USA` was investigated and confirmed to represent Concord-Padgett Regional Airport in Concord, North Carolina.
- Retained `USA` as a valid airport code.

**State codes**

- Reviewed state and territory codes, including `PR`, `VI` and `TT`.
- `PR` represents Puerto Rico.
- `VI` represents the U.S. Virgin Islands.
- `TT` was found in records involving destinations such as Guam, Saipan and Pago Pago. Its exact interpretation was not conclusively established.

**Decision:** Retained the original categorical values. The `TT` code was flagged for documentation rather than being replaced with an assumed value.

### 2.5 Date and Time Validation

Validated date-related columns against `FlightDate`.

**Date validation:**
- `Year`
- `Quarter`
- `Month`
- `DayofMonth`
- `DayOfWeek`

All date components matched `FlightDate` after accounting for the difference between BigQuery's `DAYOFWEEK` numbering and the dataset's Monday-to-Sunday numbering convention.

For comparison, the following expression was used to convert BigQuery's day numbering to Monday = 1 through Sunday = 7:

```sql
MOD(EXTRACT(DAYOFWEEK FROM FlightDate) + 5, 7) + 1
```

**Time validation:**

Reviewed scheduled and actual departure and arrival time columns:
- `CRSDepTime`
- `CRSArrTime`
- `DepTime`
- `ArrTime`

Some records contained the value `2400`, representing midnight in the dataset's time convention.

**Decision:**
- Retained `2400` values rather than converting them directly.
- No invalid minute components or negative time values were identified.
- Missing actual departure and arrival times were retained where applicable.

### 2.6 Missing Value Handling

Reviewed missing values in operational and delay-related columns.

Key findings:
- `DepDelay`: 98,591 missing values.
- `ArrDelay`: 122,135 missing values.
- `CancellationCode`: 6,898,743 missing values.

Missing values were investigated based on flight operational status.

**Handling decisions:**

| Column / Situation | Decision |
|---|---|
| Missing `DepDelay` for cancelled flights | Retained as NULL |
| Missing `ArrDelay` for cancelled flights | Retained as NULL |
| Missing `ArrDelay` for diverted flights | Retained as NULL |
| Missing `CancellationCode` for non-cancelled flights | Retained as NULL |
| One normal flight with missing arrival information | Retained and classified as Unknown |
| Missing delay cause values for flights without recorded causes | Retained as NULL |

**Important considerations:**
- NULL values were not replaced with zero.
- No records were removed simply because they contained missing values.
- Missing delay information was not imputed.
- Cancelled and diverted flights were retained because they are relevant to operational performance analysis.

### 2.7 Duplicate Record Handling

Performed a duplicate check using a composite key consisting of:

- `FlightDate`
- `Reporting_Airline`
- `Flight_Number_Reporting_Airline`
- `OriginCityName`
- `DestCityName`
- `CRSDepTime`

**Findings:**
- No duplicate groups were detected using the selected composite key.
- No duplicate records were removed.

**Decision:** Retained all records.

*Note: This check evaluates duplicates based on the selected composite key and does not establish uniqueness under every possible combination of columns.*

### 2.8 Extreme and Invalid Delay Values

Investigated unusually high delay values exceeding 24 hours (1,440 minutes).

**Findings:**
- 637 records had `DepDelay` greater than 1,440 minutes.
- 643 records had `ArrDelay` greater than 1,440 minutes.
- 665 unique records had either departure or arrival delays exceeding 24 hours.

Further investigation showed that many records contained matching multi-day delay patterns when comparing scheduled and actual clock times.

A small number of records had 60-minute differences between the expected and recorded clock-time relationships. These differences may be related to daylight saving time transitions, but this was not conclusively verified.

**Decision:**
- Retained extreme delay records.
- Did not cap, delete or replace delay values.
- Flagged the unusual records for consideration during analysis.

Negative delay values were also reviewed.

- Negative departure delays represent flights departing earlier than scheduled.
- Negative arrival delays represent flights arriving earlier than scheduled.
- No delays below -1,440 minutes were detected.

**Decision:** Retained negative delay values because early departures and arrivals are valid operational outcomes.

### 2.9 Delay Cause Columns

Reviewed the following columns:

- `CarrierDelay`
- `WeatherDelay`
- `NASDelay`
- `SecurityDelay`
- `LateAircraftDelay`

**Findings:**
- No negative values were detected.
- NULL values were present for flights without recorded delay cause information.
- Delayed flights had recorded values in these columns.

**Decision:**
- Retained NULL values.
- Did not replace NULL with zero.
- Preserved the distinction between no recorded cause information and a recorded delay cause of zero minutes.

---

## 3. Analytical Feature Engineering

### 3.1 Create FlightStatus Column

Added a derived categorical column named `FlightStatus` to classify each flight based on its operational outcome.

The classification rules were:

| Condition | FlightStatus |
|---|---|
| `Cancelled = 1` | Cancelled |
| `Diverted = 1` | Diverted |
| `ArrDelay IS NULL` | Unknown |
| `ArrDelay >= 15` | Delayed |
| Otherwise | On Time |

The 15-minute threshold was used to identify delayed arrivals.

**SQL implementation:**

```sql
CREATE OR REPLACE TABLE
  `projectmodule3-494603.airline_analysis.flights_cleaned_v2` AS
SELECT
    *,
    CASE
        WHEN Cancelled = 1 THEN 'Cancelled'
        WHEN Diverted = 1 THEN 'Diverted'
        WHEN ArrDelay IS NULL THEN 'Unknown'
        WHEN ArrDelay >= 15 THEN 'Delayed'
        ELSE 'On Time'
    END AS FlightStatus
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;
```

**Purpose:**

The `FlightStatus` column simplifies the classification of flight outcomes and supports:
- On-time performance analysis.
- Delayed flight comparisons.
- Cancellation rate analysis.
- Diversion rate analysis.
- Airline performance comparisons.

---

## 4. Final Dataset Preparation

The final analytical table was created with the additional `FlightStatus` column.

| Metric | Final Result |
|---|---:|
| Total records | 7,001,619 |
| Original columns | 40 |
| Additional columns | 1 |
| Final columns | 41 |
| Unique flight dates | 365 |
| Records removed | 0 |

### Flight Status Distribution

| Flight Status | Records |
|---|---:|
| On Time | 5,344,846 |
| Delayed | 1,534,638 |
| Cancelled | 102,876 |
| Diverted | 19,258 |
| Unknown | 1 |
| **Total** | **7,001,619** |

All flight status counts reconcile with the total number of records.

---

## 5. Data Cleaning Conclusion

The dataset preparation process focused on validating data consistency, investigating unusual values, handling missing information appropriately and creating an analytical classification column.

Key outcomes:

1. Preserved the original raw dataset.
2. No unnecessary data type conversions or text standardization were required.
3. Retained valid categorical codes, including unusual values that were investigated.
4. Preserved missing values instead of applying inappropriate replacements.
5. No duplicate groups were detected using the selected composite key.
6. Retained extreme and negative delay values for further analysis.
7. Created the `FlightStatus` column for analytical use.
8. Preserved all 7,001,619 records.

**Final analytical dataset:** `flights_cleaned_v2`

The prepared dataset is ready for the next phase: **Exploratory Data Analysis (EDA)**.

---

## 6. Notes and Limitations

- Extreme delays exceeding 24 hours were retained because they may represent multi-day operational delays.
- Some extreme delay records showed 60-minute clock-time discrepancies. A possible daylight saving time relationship was identified but not verified.
- The `TT` state code requires further interpretation before any mapping or transformation is considered.
- The duplicate check was based on a selected composite key.
- Missing values were retained where they represented unavailable or non-applicable operational information.
- `FlightStatus` uses arrival delay as its classification basis, with cancelled and diverted flights given priority in the classification logic.

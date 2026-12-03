# EDA 1: Airline On-Time Performance

## Business Question

Which airlines have the highest and lowest on-time performance (OTP) in 2025?

## Objective

To evaluate and compare the on-time performance of 14 US airlines throughout 2025.

The analysis aims to:

- Identify airlines with the highest and lowest OTP.
- Compare the number of on-time and delayed flights across airlines.
- Examine the relationship between flight volume and on-time performance.
- Understand the differences in punctuality across airlines.

## Methodology

### 1. OTP Definition

On-Time Performance (OTP) measures the percentage of eligible flights that arrive less than 15 minutes after their scheduled arrival time.

**Formula:**

OTP (%) = (On-Time Flights / Eligible Flights) × 100

### 2. Eligible Flights

Only flights classified as `On Time` or `Delayed` were included in the OTP calculation.

| Flight Status | Included in OTP? |
|---|---|
| On Time | Yes |
| Delayed | Yes |
| Cancelled | No |
| Diverted | No |
| Unknown | No |

A flight was classified as:

- **On Time:** Arrival delay below 15 minutes.
- **Delayed:** Arrival delay of 15 minutes or more.

Cancelled, diverted and unknown flights were excluded because they do not have a valid arrival outcome for this OTP calculation.

### 3. SQL Calculation

Data was grouped by `Reporting_Airline` to calculate:

- Total eligible flights.
- Number of on-time flights.
- Number of delayed flights.
- OTP percentage.

The results were sorted in descending order based on OTP percentage to identify the highest-performing airlines.

**SQL Query:**

```sql
SELECT
    Reporting_Airline,

    COUNT(*) AS total_eligible_flights,

    COUNTIF(FlightStatus = 'On Time') AS on_time_flights,

    COUNTIF(FlightStatus = 'Delayed') AS delayed_flights,

    ROUND(
        COUNTIF(FlightStatus = 'On Time') * 100.0
        / COUNT(*),
        2
    ) AS otp_percentage

FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`

WHERE FlightStatus IN ('On Time', 'Delayed')

GROUP BY Reporting_Airline

ORDER BY otp_percentage DESC;
```

## Results

### Airline OTP Ranking

| Rank | Airline | Eligible Flights | On-Time Flights | Delayed Flights | OTP (%) |
|---:|:---:|---:|---:|---:|---:|
| 1 | HA | 79,335 | 65,625 | 13,710 | 82.72 |
| 2 | DL | 1,012,427 | 812,025 | 200,402 | 80.21 |
| 3 | OO | 825,202 | 654,206 | 170,996 | 79.28 |
| 4 | MQ | 291,835 | 230,435 | 61,400 | 78.96 |
| 5 | WN | 1,376,837 | 1,082,262 | 294,575 | 78.60 |
| 6 | NK | 191,191 | 150,260 | 40,931 | 78.59 |
| 7 | UA | 786,377 | 617,562 | 168,815 | 78.53 |
| 8 | YX | 334,043 | 262,186 | 71,857 | 78.49 |
| 9 | AS | 241,927 | 186,040 | 55,887 | 76.90 |
| 10 | G4 | 129,892 | 97,464 | 32,428 | 75.03 |
| 11 | AA | 952,841 | 707,852 | 244,989 | 74.29 |
| 12 | B6 | 226,703 | 167,415 | 59,288 | 73.85 |
| 13 | OH | 236,682 | 171,524 | 65,158 | 72.47 |
| 14 | F9 | 194,192 | 139,990 | 54,202 | 72.09 |

### Overall Results

| Metric | Result |
|---|---:|
| Total Eligible Flights | 6,879,484 |
| Total On-Time Flights | 5,344,846 |
| Total Delayed Flights | 1,534,638 |
| Overall OTP | 77.69% |

## Key Findings

### 1. Hawaiian Airlines (HA) recorded the highest OTP

- Ranked first with an OTP of 82.72%.
- Recorded 65,625 on-time flights out of 79,335 eligible flights.
- Only 17.28% of its eligible flights were delayed.

### 2. Frontier Airlines (F9) recorded the lowest OTP

- Ranked last with an OTP of 72.09%.
- Recorded 139,990 on-time flights out of 194,192 eligible flights.
- Approximately 27.91% of its eligible flights were delayed.

### 3. The OTP gap between the highest and lowest airlines was 10.63 percentage points

- HA recorded the highest OTP at 82.72%.
- F9 recorded the lowest OTP at 72.09%.
- This indicates a noticeable difference in punctuality performance across the airlines.

### 4. Delta Air Lines (DL) achieved strong OTP at a large operating scale

- Ranked second with an OTP of 80.21%.
- Operated 1,012,427 eligible flights.
- Demonstrated relatively high punctuality despite having more than one million eligible flights.

### 5. Southwest Airlines (WN) recorded the highest eligible flight volume

- Operated 1,376,837 eligible flights.
- Recorded an OTP of 78.60%.
- Had the largest eligible flight volume among the 14 airlines.

### 6. Overall OTP across all 14 airlines was 77.69%

- Out of 6,879,484 eligible flights, 5,344,846 arrived on time.
- The remaining 1,534,638 flights experienced arrival delays of at least 15 minutes.

## Business Insights

### 1. High punctuality should be evaluated alongside operating scale

HA achieved the highest OTP, but its eligible flight volume was considerably smaller than that of major airlines such as DL and WN.

Therefore, OTP alone may not provide a complete picture of an airline's operational performance.

### 2. Delta Air Lines demonstrated a strong combination of punctuality and flight volume

DL achieved an OTP above 80% while operating more than one million eligible flights.

This makes DL an interesting airline for further investigation in terms of operational consistency.

### 3. Airlines showed considerable differences in punctuality

The 10.63 percentage-point gap between HA and F9 suggests that airline punctuality performance varied considerably across the dataset.

Further analysis is required to understand whether these differences are associated with delay causes, monthly trends or other operational factors.

### 4. Flight volume and OTP should be considered together

Airlines with larger flight volumes may experience different operational challenges compared with airlines operating fewer flights.

Comparing both metrics provides a more balanced perspective when evaluating airline performance.

## Conclusion

The analysis identified Hawaiian Airlines (HA) as the highest-performing airline in terms of OTP, while Frontier Airlines (F9) recorded the lowest OTP in 2025.

Delta Air Lines (DL) also demonstrated strong punctuality performance while operating at a considerably larger scale.

Overall, the 14 airlines achieved an OTP of 77.69% across approximately 6.88 million eligible flights.

These findings provide an initial overview of airline punctuality and establish a foundation for further investigation into flight delays, cancellations, diversions and their underlying causes.

**Next Analysis:** EDA 2 – Airline Operational Performance.

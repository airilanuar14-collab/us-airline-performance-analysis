# EDA 2: Airline Operational Performance

## Business Question

Which airlines have the highest rates of flight delays, cancellations, and diversions?

## Objective

To evaluate and compare the operational performance of 14 US airlines throughout 2025 by examining their flight delay, cancellation, and diversion rates.

The analysis aims to identify airlines with the highest and lowest operational disruption rates and understand the differences between disruption rates and actual flight volumes.

## Methodology

### 1. Operational Performance Metrics

Three key metrics were used to evaluate airline operational performance:

| Metric | Formula | Denominator |
|---|---|---|
| Delay Rate | Delayed Flights / Eligible Flights × 100 | On-Time + Delayed Flights |
| Cancellation Rate | Cancelled Flights / Total Flights × 100 | All Flights |
| Diversion Rate | Diverted Flights / Total Flights × 100 | All Flights |

**Flight classification:**
- On Time: `FlightStatus = 'On Time'`
- Delayed: `FlightStatus = 'Delayed'`
- Cancelled: `FlightStatus = 'Cancelled'`
- Diverted: `FlightStatus = 'Diverted'`

Delay rate uses only eligible flights (On-Time and Delayed) because cancelled and diverted flights are not included in the arrival punctuality calculation.

Cancellation and diversion rates use total flights as the denominator to measure the proportion of all scheduled flights affected by these operational outcomes.

### 2. SQL Query

```sql
SELECT
    Reporting_Airline,

    -- Flight volume
    COUNT(*) AS total_flights,

    -- Delay performance
    COUNTIF(FlightStatus IN ('On Time', 'Delayed')) AS eligible_flights,
    COUNTIF(FlightStatus = 'Delayed') AS delayed_flights,

    ROUND(
        COUNTIF(FlightStatus = 'Delayed') * 100.0
        / COUNTIF(FlightStatus IN ('On Time', 'Delayed')),
        2
    ) AS delay_rate,

    -- Cancellation performance
    COUNTIF(FlightStatus = 'Cancelled') AS cancelled_flights,

    ROUND(
        COUNTIF(FlightStatus = 'Cancelled') * 100.0
        / COUNT(*),
        2
    ) AS cancellation_rate,

    -- Diversion performance
    COUNTIF(FlightStatus = 'Diverted') AS diverted_flights,

    ROUND(
        COUNTIF(FlightStatus = 'Diverted') * 100.0
        / COUNT(*),
        2
    ) AS diversion_rate

FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`

GROUP BY Reporting_Airline

ORDER BY delay_rate DESC;
```

## Results

### 1. Airline Operational Performance

The following table presents the operational performance of all 14 airlines, ranked by delay rate.

| Airline | Total Flights | Delayed Flights | Delay Rate (%) | Cancelled Flights | Cancellation Rate (%) | Diverted Flights | Diversion Rate (%) |
|---|---:|---:|---:|---:|---:|---:|---:|
| F9 | 198,065 | 54,202 | 27.91 | 3,508 | 1.77 | 365 | 0.18 |
| OH | 248,735 | 65,158 | 27.53 | 11,394 | 4.58 | 659 | 0.26 |
| B6 | 231,413 | 59,288 | 26.15 | 3,825 | 1.65 | 885 | 0.38 |
| AA | 973,653 | 244,989 | 25.71 | 17,679 | 1.82 | 3,133 | 0.32 |
| G4 | 130,899 | 32,428 | 24.97 | 615 | 0.47 | 392 | 0.30 |
| AS | 245,588 | 55,887 | 23.10 | 2,974 | 1.21 | 687 | 0.28 |
| YX | 346,036 | 71,857 | 21.51 | 11,298 | 3.26 | 694 | 0.20 |
| UA | 795,271 | 168,815 | 21.47 | 6,527 | 0.82 | 2,367 | 0.30 |
| NK | 194,515 | 40,931 | 21.41 | 2,927 | 1.50 | 397 | 0.20 |
| WN | 1,391,885 | 294,575 | 21.40 | 11,799 | 0.85 | 3,249 | 0.23 |
| MQ | 299,322 | 61,400 | 21.04 | 6,713 | 2.24 | 774 | 0.26 |
| OO | 839,821 | 170,996 | 20.72 | 11,843 | 1.41 | 2,776 | 0.33 |
| DL | 1,026,332 | 200,402 | 19.79 | 11,114 | 1.08 | 2,791 | 0.27 |
| HA | 80,084 | 13,710 | 17.28 | 660 | 0.82 | 89 | 0.11 |

### 2. Highest and Lowest Operational Disruption Rates

| Metric | Highest Rate | Lowest Rate |
|---|---|---|
| Delay Rate | F9 (27.91%) | HA (17.28%) |
| Cancellation Rate | OH (4.58%) | G4 (0.47%) |
| Diversion Rate | B6 (0.38%) | HA (0.11%) |

### 3. Flight Disruption Volume

The airlines with the highest number of affected flights were:

| Disruption Type | Airline | Number of Flights |
|---|---|---:|
| Delays | WN | 294,575 |
| Cancellations | AA | 17,679 |
| Diversions | WN | 3,249 |

## Key Findings

1. **F9 recorded the highest delay rate at 27.91%.** Approximately 28 out of every 100 eligible flights experienced an arrival delay of at least 15 minutes.

2. **HA recorded the lowest delay rate at 17.28%.** This indicates a comparatively stronger arrival punctuality performance among the 14 airlines.

3. **OH had the highest cancellation rate at 4.58%.** This was considerably higher than the other airlines, indicating a larger proportion of its scheduled flights were cancelled.

4. **G4 recorded the lowest cancellation rate at 0.47%.** Despite having a relatively high delay rate of 24.97%, its cancellation rate was the lowest among the airlines.

5. **B6 had the highest diversion rate at 0.38%,** while HA recorded the lowest at 0.11%.

6. **WN recorded the highest number of delayed flights (294,575) and diverted flights (3,249).** Its high flight volume contributed to a larger absolute number of affected flights.

7. **AA recorded the highest number of cancellations (17,679),** despite OH having the highest cancellation rate. This highlights the difference between disruption rates and actual disruption volumes.

## Business Insights

### 1. Operational Disruption Rates Differ Across Airlines

The results show that airlines face different types of operational challenges. F9 had the highest delay rate, OH had the highest cancellation rate, and B6 had the highest diversion rate.

This suggests that operational performance should be evaluated using multiple indicators rather than relying on a single metric.

### 2. High Flight Volume Can Result in Higher Disruption Counts

WN recorded the highest number of delayed and diverted flights. However, its delay rate was 21.40%, which was lower than several airlines with smaller flight volumes.

This demonstrates why both absolute flight counts and percentage rates are important when evaluating airline performance.

### 3. Delay Performance and Cancellation Performance Are Not Necessarily the Same

G4 had a relatively high delay rate but the lowest cancellation rate. Conversely, OH had a high delay rate and the highest cancellation rate.

This indicates that an airline's ability to maintain scheduled flights and its ability to operate flights on time are two different aspects of operational performance.

## Conclusion

The analysis identified significant differences in operational disruption rates among the 14 US airlines in 2025.

F9 recorded the highest delay rate, OH had the highest cancellation rate, and B6 had the highest diversion rate. Meanwhile, HA demonstrated the lowest delay and diversion rates, while G4 had the lowest cancellation rate.

The findings also highlight the importance of distinguishing between disruption rates and actual disruption volumes. Airlines with larger flight operations may record more affected flights even when their disruption rates are comparatively lower.

Overall, evaluating delay, cancellation, and diversion rates together provides a more comprehensive view of airline operational performance.

## Next Analysis

**EDA 3: Delay Performance Analysis**

The next analysis will investigate average departure and arrival delays across different airlines to identify which airlines experience the longest delays and compare their delay severity.

**Business Question:**

How do average departure and arrival delays compare across different airlines?

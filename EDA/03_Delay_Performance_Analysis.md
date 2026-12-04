# EDA 3: Delay Performance Analysis

## Business Question

How do average departure and arrival delays compare across different airlines?

## Objective

To compare the average departure and arrival delays across 14 US airlines throughout 2025.

The analysis aims to identify airlines with the longest and shortest average delays and examine the differences between departure and arrival delays to understand how delay patterns change during flight operations.

## Methodology

### 1. Delay Metrics

Two main metrics were used to evaluate airline delay performance:

| Metric | Description | Unit |
|---|---|---|
| Average Departure Delay | Average difference between actual and scheduled departure times | Minutes |
| Average Arrival Delay | Average difference between actual and scheduled arrival times | Minutes |

**Interpretation of delay values:**
- Positive values indicate flights departed or arrived later than scheduled.
- Negative values indicate flights departed or arrived earlier than scheduled.
- Zero indicates flights operated exactly on schedule.
- NULL values indicate missing delay information and are excluded from average calculations.

Negative delay values were retained because early departures and arrivals are valid operational outcomes.

### 2. SQL Query 1 – Average Delay by Airline

The first query calculates average departure and arrival delays separately for each airline, using all available delay records.

```sql
SELECT
    Reporting_Airline,

    COUNT(DepDelay) AS flights_with_departure_delay_data,
    ROUND(AVG(DepDelay), 2) AS avg_departure_delay,

    COUNT(ArrDelay) AS flights_with_arrival_delay_data,
    ROUND(AVG(ArrDelay), 2) AS avg_arrival_delay

FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`

GROUP BY Reporting_Airline

ORDER BY avg_arrival_delay DESC;
```

### 3. SQL Query 2 – Average Delay Difference

The second query compares departure and arrival delays using only flights with both delay values available.

This ensures that both averages are calculated from the same group of flights.

```sql
SELECT
    Reporting_Airline,

    COUNTIF(DepDelay IS NOT NULL AND ArrDelay IS NOT NULL)
        AS flights_with_both_delay_data,

    ROUND(AVG(DepDelay), 2) AS avg_departure_delay,
    ROUND(AVG(ArrDelay), 2) AS avg_arrival_delay,

    ROUND(
        AVG(DepDelay - ArrDelay),
        2
    ) AS avg_delay_difference

FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`

WHERE DepDelay IS NOT NULL
  AND ArrDelay IS NOT NULL

GROUP BY Reporting_Airline

ORDER BY avg_delay_difference DESC;
```

**Delay Difference Formula:**

Average Delay Difference = Average Departure Delay − Average Arrival Delay

A positive difference indicates that the average arrival delay is lower than the average departure delay.

This metric is used as an indicator of average delay reduction, rather than a definitive measure of airline recovery efficiency.

## Results

### 1. Average Departure and Arrival Delays

The following table presents the average departure and arrival delays for all 14 airlines.

| Airline | Flights with Departure Data | Avg Departure Delay (min) | Flights with Arrival Data | Avg Arrival Delay (min) |
|---|---:|---:|---:|---:|
| OH | 237,760 | 20.97 | 236,682 | 17.32 |
| F9 | 194,791 | 19.44 | 194,192 | 14.84 |
| AA | 956,599 | 19.01 | 952,841 | 13.69 |
| G4 | 130,295 | 15.30 | 129,892 | 13.01 |
| B6 | 227,733 | 16.57 | 226,703 | 10.95 |
| OO | 828,216 | 12.67 | 825,202 | 9.15 |
| UA | 789,263 | 12.28 | 786,377 | 7.31 |
| HA | 79,449 | 7.85 | 79,335 | 6.78 |
| NK | 191,714 | 12.88 | 191,191 | 6.60 |
| YX | 335,364 | 10.00 | 334,043 | 6.39 |
| MQ | 292,964 | 9.32 | 291,835 | 6.24 |
| WN | 1,380,337 | 12.82 | 1,376,837 | 6.05 |
| DL | 1,015,679 | 11.62 | 1,012,427 | 5.69 |
| AS | 242,864 | 8.24 | 241,927 | 4.80 |

### 2. Average Delay Difference

The following results compare departure and arrival delays using flights with both values available.

| Rank | Airline | Flights with Both Delay Data | Avg Departure Delay (min) | Avg Arrival Delay (min) | Avg Delay Difference (min) |
|---:|---|---:|---:|---:|---:|
| 1 | WN | 1,376,837 | 12.79 | 6.05 | 6.74 |
| 2 | NK | 191,191 | 12.84 | 6.60 | 6.24 |
| 3 | DL | 1,012,427 | 11.48 | 5.69 | 5.78 |
| 4 | B6 | 226,703 | 16.44 | 10.95 | 5.48 |
| 5 | AA | 952,841 | 18.91 | 13.69 | 5.21 |
| 6 | UA | 786,377 | 12.16 | 7.31 | 4.85 |
| 7 | F9 | 194,192 | 19.31 | 14.84 | 4.47 |
| 8 | OO | 825,202 | 12.61 | 9.15 | 3.46 |
| 9 | OH | 236,682 | 20.76 | 17.32 | 3.44 |
| 10 | YX | 334,043 | 9.83 | 6.39 | 3.44 |
| 11 | AS | 241,927 | 8.16 | 4.80 | 3.35 |
| 12 | MQ | 291,835 | 9.23 | 6.24 | 3.00 |
| 13 | G4 | 129,892 | 15.27 | 13.01 | 2.26 |
| 14 | HA | 79,335 | 7.82 | 6.78 | 1.04 |

## Key Findings

1. **OH recorded the highest average departure delay at 20.97 minutes and the highest average arrival delay at 17.32 minutes** in the first analysis. It also maintained the highest average departure and arrival delays in the matched-flight analysis, at 20.76 and 17.32 minutes respectively.

2. **AS recorded the lowest average arrival delay at 4.80 minutes**, while HA had the lowest average departure delay in the matched-flight analysis at 7.82 minutes.

3. **F9 and AA also experienced relatively high average departure and arrival delays.** In the matched-flight analysis, F9 recorded an average departure delay of 19.31 minutes and an average arrival delay of 14.84 minutes, while AA recorded 18.91 and 13.69 minutes respectively.

4. **All 14 airlines recorded lower average arrival delays than departure delays.** This indicates that the average delay decreased between departure and arrival across the airlines.

5. **WN recorded the largest average delay difference at 6.74 minutes**, followed by NK at 6.24 minutes and DL at 5.78 minutes.

6. **HA recorded the smallest average delay difference at 1.04 minutes.** Its average departure delay was already relatively low at 7.82 minutes, compared with its average arrival delay of 6.78 minutes.

7. **WN and DL maintained relatively low average arrival delays despite their high flight volumes.** WN had 1.38 million flights with departure delay data, while DL had approximately 1.02 million.

## Business Insights

### 1. Significant Differences in Airline Delay Performance

The results show considerable differences in average delay duration among airlines.

OH, F9, and AA consistently recorded relatively high average departure and arrival delays. In contrast, AS, DL, and WN recorded comparatively lower average arrival delays.

This suggests that airline operational performance should be evaluated not only by the frequency of delayed flights but also by the average duration of those delays.

### 2. Departure Delays Are Lower by the Time Flights Arrive

All 14 airlines recorded lower average arrival delays than departure delays.

This indicates that the average delay observed at departure was smaller by the time flights arrived at their destinations.

However, this difference alone does not prove that airlines actively recovered delays through operational improvements. Other factors, including flight schedules, route characteristics, and flight duration, may also influence the results.

### 3. High Flight Volume Does Not Necessarily Mean Longer Average Delays

WN and DL operated relatively large numbers of flights while maintaining comparatively low average arrival delays.

This demonstrates that flight volume and average delay duration measure different aspects of airline performance.

Airline performance should therefore be assessed using both operational scale and delay-related indicators.

## Conclusion

The analysis identified significant differences in average departure and arrival delays among the 14 US airlines in 2025.

OH recorded the highest average departure and arrival delays, while AS had the lowest average arrival delay. WN recorded the largest average delay difference between departure and arrival, whereas HA recorded the smallest.

All 14 airlines experienced lower average arrival delays than departure delays, suggesting that average delays decreased between the two stages of flight operations.

Overall, the findings highlight the importance of analysing both delay frequency and delay duration to obtain a more comprehensive understanding of airline performance.

## Next Analysis

**EDA 4: Delay Causes Analysis**

The next analysis will investigate the main causes of flight delays and determine how much each cause contributes to total delay minutes.

**Business Question:**

What are the main causes of flight delays, and how much does each cause contribute to total delay minutes?

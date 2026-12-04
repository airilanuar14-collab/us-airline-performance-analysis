# EDA 4 – Flight Delay and Cancellation Causes

## 1. Business Questions

1. What are the main causes of flight delays, and how much does each cause contribute to total delay minutes?
2. What are the main causes of flight cancellations?
3. How do delay and cancellation causes vary across different airlines?

## 2. Objectives

- Identify the main reported causes of flight delays.
- Measure each delay cause's contribution to total delay minutes.
- Identify the most common reported causes of flight cancellations.
- Compare delay and cancellation patterns across airlines.
- Identify potential areas for operational improvement.

## 3. Delay Cause Analysis

### 3.1 Understanding Delay Categories

The dataset contains five reported flight delay categories:

| Column | Delay Cause | Description |
|---|---|---|
| CarrierDelay | Carrier Delay | Delays related to circumstances within the airline's control, such as maintenance, crew, baggage handling and fueling |
| WeatherDelay | Weather Delay | Delays caused by significant or extreme weather conditions |
| NASDelay | National Aviation System (NAS) Delay | Delays related to air traffic control, airport operations, heavy traffic and certain weather conditions |
| SecurityDelay | Security Delay | Delays caused by security-related incidents, screening equipment or terminal evacuations |
| LateAircraftDelay | Late Aircraft Delay | Delays caused when the same aircraft arrives late from its previous flight |

**Methodology:**

- `COALESCE(column, 0)` is used in the aggregation to treat NULL delay-cause values as zero for summation.
- The original dataset is not modified.
- A flight may have more than one reported delay cause.
- Therefore, affected flight counts across different causes may overlap.
- Delay minutes represent the reported minutes attributed to each cause.

### 3.2 SQL Query 1 – Overall Delay Causes

```sql
WITH delay_causes AS (
    SELECT
        'Carrier Delay' AS delay_cause,
        SUM(COALESCE(CarrierDelay, 0)) AS total_delay_minutes,
        COUNTIF(CarrierDelay > 0) AS affected_flights
    FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`

    UNION ALL
    SELECT 'Weather Delay', SUM(COALESCE(WeatherDelay, 0)), COUNTIF(WeatherDelay > 0)
    FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`

    UNION ALL
    SELECT 'NAS Delay', SUM(COALESCE(NASDelay, 0)), COUNTIF(NASDelay > 0)
    FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`

    UNION ALL
    SELECT 'Security Delay', SUM(COALESCE(SecurityDelay, 0)), COUNTIF(SecurityDelay > 0)
    FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`

    UNION ALL
    SELECT 'Late Aircraft Delay', SUM(COALESCE(LateAircraftDelay, 0)), COUNTIF(LateAircraftDelay > 0)
    FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
)
SELECT
    delay_cause,
    affected_flights,
    total_delay_minutes,
    ROUND(
        total_delay_minutes * 100.0 / SUM(total_delay_minutes) OVER (),
        2
    ) AS percentage_of_total_delay
FROM delay_causes
ORDER BY total_delay_minutes DESC;
```

### 3.3 Query 1 Results – Overall Delay Causes

| Delay Cause | Affected Flights | Total Delay Minutes | Contribution |
|---|---:|---:|---:|
| Late Aircraft Delay | 774,405 | 43,862,971 | 39.19% |
| Carrier Delay | 805,311 | 36,326,377 | 32.45% |
| NAS Delay | 793,120 | 24,483,761 | 21.87% |
| Weather Delay | 100,103 | 7,108,714 | 6.35% |
| Security Delay | 5,100 | 152,802 | 0.14% |
| **Total** | | **111,934,625** | **100.00%** |

### 3.4 Key Findings – Overall Delay Causes

1. **Late Aircraft Delay was the largest contributor**, accounting for 43.86 million delay minutes (39.19%).
2. **Carrier Delay ranked second**, contributing 36.33 million minutes (32.45%).
3. **NAS Delay contributed 21.87%**, equivalent to 24.48 million minutes.
4. **Weather Delay accounted for 6.35%**, or approximately 7.11 million minutes.
5. **Security Delay had the smallest contribution**, representing only 0.14% of total delay minutes.

Late Aircraft Delay and Carrier Delay together accounted for **71.64% of total reported delay minutes**, indicating that aircraft rotation and airline-related operations are important areas for further investigation.

### 3.5 SQL Query 2 – Delay Causes by Airline

```sql
WITH airline_delay_causes AS (
    SELECT Reporting_Airline, 'Carrier Delay' AS delay_cause,
        SUM(COALESCE(CarrierDelay, 0)) AS total_delay_minutes
    FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
    GROUP BY Reporting_Airline

    UNION ALL
    SELECT Reporting_Airline, 'Weather Delay',
        SUM(COALESCE(WeatherDelay, 0))
    FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
    GROUP BY Reporting_Airline

    UNION ALL
    SELECT Reporting_Airline, 'NAS Delay',
        SUM(COALESCE(NASDelay, 0))
    FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
    GROUP BY Reporting_Airline

    UNION ALL
    SELECT Reporting_Airline, 'Security Delay',
        SUM(COALESCE(SecurityDelay, 0))
    FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
    GROUP BY Reporting_Airline

    UNION ALL
    SELECT Reporting_Airline, 'Late Aircraft Delay',
        SUM(COALESCE(LateAircraftDelay, 0))
    FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
    GROUP BY Reporting_Airline
),
calculated_shares AS (
    SELECT
        Reporting_Airline,
        delay_cause,
        total_delay_minutes,
        ROUND(
            total_delay_minutes * 100.0 /
            SUM(total_delay_minutes) OVER (PARTITION BY Reporting_Airline),
            2
        ) AS percentage_of_airline_delay
    FROM airline_delay_causes
)
SELECT *
FROM calculated_shares
ORDER BY Reporting_Airline, total_delay_minutes DESC;
```

### 3.6 Key Findings – Delay Causes by Airline

The dominant delay cause for each airline was identified based on its share of total reported delay minutes.

| Airline | Dominant Delay Cause | Share |
|---|---|---:|
| AA | Late Aircraft Delay | 45.73% |
| AS | Late Aircraft Delay | 39.75% |
| B6 | Late Aircraft Delay | 41.82% |
| DL | Carrier Delay | 42.80% |
| F9 | Late Aircraft Delay | 50.31% |
| G4 | Late Aircraft Delay | 40.37% |
| HA | Carrier Delay | 61.70% |
| MQ | Late Aircraft Delay | 43.72% |
| NK | NAS Delay | 46.41% |
| OH | Late Aircraft Delay | 50.35% |
| OO | Carrier Delay | 47.58% |
| UA | Late Aircraft Delay | 36.52% |
| WN | Late Aircraft Delay | 51.25% |
| YX | Late Aircraft Delay | 36.60% |

**Key observations:**

1. Late Aircraft Delay was the dominant cause for 10 out of 14 airlines.
2. Carrier Delay was the dominant cause for three airlines: DL, HA and OO.
3. NAS Delay was the dominant cause for NK.
4. WN, OH and F9 each recorded more than 50% of their reported delay minutes from Late Aircraft Delay.
5. HA had the highest Carrier Delay contribution at 61.70%.
6. NK recorded a relatively high NAS Delay contribution of 46.41%.

**Business interpretation:**

The results suggest that delay management priorities may differ across airlines.

- Airlines dominated by Late Aircraft Delay could investigate aircraft turnaround times, schedule buffers and aircraft rotation.
- Airlines dominated by Carrier Delay could review maintenance planning, crew availability and internal operational processes.
- Airlines dominated by NAS Delay could investigate exposure to air traffic congestion and airport operating constraints.

These are potential areas for further investigation rather than confirmed root causes.

---

## 4. Flight Cancellation Cause Analysis

### 4.1 Understanding Cancellation Categories

The dataset contains four reported cancellation categories:

| Code | Cancellation Cause | Description |
|---|---|---|
| A | Air Carrier | Cancellation due to circumstances within the airline's control |
| B | Weather | Cancellation caused by extreme weather conditions |
| C | National Aviation System (NAS) | Cancellation related to airport operations, air traffic control and other national aviation system factors |
| D | Security | Cancellation caused by security-related incidents |

**Methodology:**

- Only records with `FlightStatus = 'Cancelled'` are included.
- Cancellation percentages are calculated using total cancelled flights as the denominator.
- Each cancelled flight is assigned a reported cancellation category.
- Late Aircraft is not a cancellation category.

### 4.2 SQL Query 1 – Overall Cancellation Causes

```sql
SELECT
    CancellationCode,
    COUNT(*) AS cancelled_flights,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_cancellations
FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
WHERE FlightStatus = 'Cancelled'
GROUP BY CancellationCode
ORDER BY cancelled_flights DESC;
```

### 4.3 Query 1 Results – Overall Cancellation Causes

| Rank | Cancellation Cause | Code | Cancelled Flights | Contribution |
|---:|---|:---:|---:|---:|
| 1 | Weather | B | 63,404 | 61.63% |
| 2 | Air Carrier | A | 21,073 | 20.48% |
| 3 | NAS | C | 18,349 | 17.84% |
| 4 | Security | D | 50 | 0.05% |
| | **Total** | | **102,876** | **100.00%** |

### 4.4 Key Findings – Overall Cancellation Causes

1. **Weather was the leading cancellation cause**, accounting for 63,404 flights or 61.63% of all cancellations.
2. **Air Carrier ranked second**, contributing 21,073 cancellations (20.48%).
3. **NAS accounted for 18,349 cancellations**, representing 17.84%.
4. **Security had a very small contribution**, with only 50 cancelled flights (0.05%).

Weather-related cancellations accounted for approximately three out of every five cancelled flights in the dataset.

### 4.5 SQL Query 2 – Cancellation Causes by Airline

```sql
SELECT
    Reporting_Airline,
    CancellationCode,
    COUNT(*) AS cancelled_flights,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (PARTITION BY Reporting_Airline),
        2
    ) AS percentage_within_airline
FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
WHERE FlightStatus = 'Cancelled'
GROUP BY
    Reporting_Airline,
    CancellationCode
ORDER BY
    Reporting_Airline,
    cancelled_flights DESC;
```

### 4.6 Key Findings – Cancellation Causes by Airline

The dominant cancellation cause for each airline was identified based on its percentage of that airline's total cancelled flights.

| Airline | Dominant Cancellation Cause | Cancelled Flights | Share |
|---|---|---:|---:|
| AA | Weather | 14,681 | 83.04% |
| AS | Air Carrier | 1,738 | 58.44% |
| B6 | NAS | 1,686 | 44.08% |
| DL | Air Carrier | 6,049 | 54.43% |
| F9 | Air Carrier | 1,780 | 50.74% |
| G4 | Weather | 361 | 58.70% |
| HA | Air Carrier | 443 | 67.12% |
| MQ | Weather | 4,337 | 64.61% |
| NK | Weather | 2,133 | 72.87% |
| OH | Weather | 8,006 | 70.27% |
| OO | Weather | 9,155 | 77.30% |
| UA | Weather | 3,352 | 51.36% |
| WN | Weather | 7,123 | 60.37% |
| YX | NAS | 5,567 | 49.27% |

**Key observations:**

1. Weather was the dominant cancellation cause for 9 out of 14 airlines.
2. Air Carrier was the dominant cause for AS, DL and HA.
3. NAS was the dominant cause for B6 and YX.
4. AA recorded the highest Weather share at 83.04%.
5. OO (77.30%), NK (72.87%) and OH (70.27%) also had high Weather shares.
6. HA recorded the highest Air Carrier share at 67.12%.
7. YX recorded the highest NAS share at 49.27%.
8. F9 had a nearly even split between Air Carrier (50.74%) and Weather (49.26%).

**Business interpretation:**

The results show that cancellation patterns differ across airlines.

- Airlines with a high Weather share may be more exposed to extreme weather disruptions.
- Airlines with a high Air Carrier share could investigate internal operational processes and resource planning.
- Airlines with a high NAS share could examine airport and air traffic system dependencies.

These patterns can help identify where further investigation may be useful, but they do not independently establish the underlying operational reasons.

---

## 5. Overall Business Insights

The combined delay and cancellation analysis reveals several important findings:

| Area | Main Finding |
|---|---|
| Overall delay causes | Late Aircraft Delay contributed the largest share at 39.19% |
| Second-largest delay cause | Carrier Delay contributed 32.45% |
| Overall cancellation causes | Weather accounted for 61.63% of cancellations |
| Dominant delay cause by airline | Late Aircraft Delay dominated 10 out of 14 airlines |
| Dominant cancellation cause by airline | Weather dominated 9 out of 14 airlines |
| Airline-specific differences | Some airlines were dominated by Carrier or NAS factors instead |

### Key Takeaways

1. Late Aircraft Delay was the largest contributor to total delay minutes, suggesting that aircraft rotation and turnaround operations deserve further investigation.
2. Weather was the leading reported cause of cancellations, accounting for more than 60% of all cancelled flights.
3. Delay and cancellation patterns vary across airlines, indicating that operational challenges are not identical across the industry.
4. Airline-specific analysis provides more useful operational context than relying solely on overall industry averages.

## 6. Methodological Limitations

- Delay cause categories represent reported delay minutes and may overlap within individual flights.
- The sum of affected flights across delay categories should not be interpreted as unique delayed flights.
- Weather Delay refers to extreme weather under the BTS classification. Certain non-extreme weather impacts may be included under NAS.
- Late Aircraft Delay identifies a late-arriving aircraft from a previous flight but does not necessarily identify the original cause of that previous delay.
- Cancellation cause percentages represent the composition of cancellations, not cancellation rates relative to total flights.
- Results are descriptive and do not establish causation or prove airline operational efficiency.
- Differences in airline routes, flight volume, airport networks and operating conditions may influence the results.

## 7. Conclusion

The analysis identifies Late Aircraft Delay as the largest contributor to total reported delay minutes, while Weather is the leading reported cause of flight cancellations in 2025.

At airline level, the results reveal different operational patterns. Most airlines have Late Aircraft Delay as their dominant delay category, while Weather is the leading cancellation category for most airlines.

These findings provide a foundation for further analysis of airline punctuality, operational disruptions and performance differences across the US aviation industry.

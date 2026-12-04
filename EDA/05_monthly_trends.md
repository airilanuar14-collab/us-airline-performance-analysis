# EDA 5 – Monthly Flight Performance Trends

## 1. Business Questions

This analysis aims to answer the following questions:

1. How do flight delay rates vary across different months?
2. How do cancellation rates vary across different months?
3. How do diversion rates vary across different months?
4. Which months experienced the highest and lowest operational disruptions?
5. How do monthly performance trends differ across airlines?

## 2. Metrics and Definitions

Three operational performance metrics are used in this analysis.

### Delay Rate

Measures the percentage of eligible flights that arrived at least 15 minutes late.

**Formula:**

Delay Rate = Delayed Flights / Eligible Flights × 100

Eligible flights include only:
- On Time
- Delayed

Cancelled, diverted, and unknown-status flights are excluded from the denominator.

### Cancellation Rate

Measures the percentage of total flights that were cancelled.

**Formula:**

Cancellation Rate = Cancelled Flights / Total Flights × 100

### Diversion Rate

Measures the percentage of total flights that were diverted.

**Formula:**

Diversion Rate = Diverted Flights / Total Flights × 100

**Important:** Delay rate uses eligible flights as its denominator, while cancellation and diversion rates use total flights. These metrics should therefore be interpreted separately.

A flight is classified as delayed when its arrival delay (`ArrDelay`) is 15 minutes or more, consistent with the project's flight-status definition.

---

## 3. SQL Analysis

### Query 1 – Monthly Operational Performance

This query calculates the monthly number of flights, delay rate, cancellation rate, and diversion rate across all airlines.

```sql
SELECT
    Month,
    COUNT(*) AS total_flights,
    COUNTIF(FlightStatus IN ('On Time', 'Delayed')) AS eligible_flights,
    COUNTIF(FlightStatus = 'On Time') AS on_time_flights,
    COUNTIF(FlightStatus = 'Delayed') AS delayed_flights,
    ROUND(
        COUNTIF(FlightStatus = 'Delayed') * 100.0 /
        COUNTIF(FlightStatus IN ('On Time', 'Delayed')),
        2
    ) AS delay_rate,
    COUNTIF(FlightStatus = 'Cancelled') AS cancelled_flights,
    ROUND(
        COUNTIF(FlightStatus = 'Cancelled') * 100.0 / COUNT(*),
        2
    ) AS cancellation_rate,
    COUNTIF(FlightStatus = 'Diverted') AS diverted_flights,
    ROUND(
        COUNTIF(FlightStatus = 'Diverted') * 100.0 / COUNT(*),
        2
    ) AS diversion_rate
FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
GROUP BY Month
ORDER BY Month;
```

### Query 1 – Results

| Month | Total Flights | Eligible Flights | On Time | Delayed | Delay Rate | Cancelled | Cancellation Rate | Diverted | Diversion Rate |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 539,747 | 522,269 | 424,139 | 98,130 | 18.79% | 16,312 | 3.02% | 1,166 | 0.22% |
| 2 | 504,884 | 496,476 | 393,374 | 103,102 | 20.77% | 7,405 | 1.47% | 1,003 | 0.20% |
| 3 | 600,872 | 592,301 | 476,267 | 116,034 | 19.59% | 6,923 | 1.15% | 1,648 | 0.27% |
| 4 | 583,950 | 577,730 | 464,126 | 113,604 | 19.66% | 4,914 | 0.84% | 1,306 | 0.22% |
| 5 | 605,648 | 597,574 | 456,536 | 141,038 | 23.60% | 6,344 | 1.05% | 1,730 | 0.29% |
| 6 | 611,575 | 599,472 | 430,067 | 169,405 | 28.26% | 9,736 | 1.59% | 2,367 | 0.39% |
| 7 | 631,428 | 612,811 | 435,799 | 177,012 | 28.89% | 15,473 | 2.45% | 3,144 | 0.50% |
| 8 | 602,378 | 593,733 | 459,813 | 133,920 | 22.56% | 6,483 | 1.08% | 2,162 | 0.36% |
| 9 | 562,439 | 558,328 | 465,469 | 92,859 | 16.63% | 2,886 | 0.51% | 1,224 | 0.22% |
| 10 | 605,844 | 601,570 | 479,319 | 122,251 | 20.32% | 3,204 | 0.53% | 1,070 | 0.18% |
| 11 | 570,550 | 555,296 | 441,126 | 114,170 | 20.56% | 14,195 | 2.49% | 1,059 | 0.19% |
| 12 | 582,304 | 571,924 | 418,811 | 153,113 | 26.77% | 9,001 | 1.55% | 1,379 | 0.24% |

### Query 1 – Key Findings

**Flight Delay Performance**
- July recorded the highest delay rate at **28.89%**, involving 177,012 delayed flights.
- June followed with a delay rate of **28.26%**.
- September recorded the lowest delay rate at **16.63%**, with 92,859 delayed flights.
- Delay rates increased noticeably from May through July before declining in August and September.

**Flight Cancellation Performance**
- January recorded the highest cancellation rate at **3.02%**, representing 16,312 cancelled flights.
- November had the second-highest cancellation rate at **2.49%**.
- September recorded the lowest cancellation rate at **0.51%**, with 2,886 cancelled flights.

**Flight Diversion Performance**
- July recorded the highest diversion rate at **0.50%**, involving 3,144 diverted flights.
- October recorded the lowest diversion rate at **0.18%**, with 1,070 diverted flights.

**Overall Observation**

July experienced the highest delay and diversion rates, making it the month with the most notable disruption in these two performance indicators.

September showed the strongest overall performance in terms of delay and cancellation rates, recording the lowest values for both metrics.

January and November also deserve attention because of their relatively high cancellation rates, even though their delay rates were not the highest.

---

### Query 2 – Monthly Operational Performance by Airline

This query breaks down monthly operational performance by airline to identify which carriers experienced the highest delay, cancellation, and diversion rates in each month.

```sql
SELECT
    Month,
    Reporting_Airline,
    COUNT(*) AS total_flights,
    COUNTIF(FlightStatus IN ('On Time', 'Delayed')) AS eligible_flights,
    COUNTIF(FlightStatus = 'Delayed') AS delayed_flights,
    ROUND(
        COUNTIF(FlightStatus = 'Delayed') * 100.0 /
        COUNTIF(FlightStatus IN ('On Time', 'Delayed')),
        2
    ) AS delay_rate,
    COUNTIF(FlightStatus = 'Cancelled') AS cancelled_flights,
    ROUND(
        COUNTIF(FlightStatus = 'Cancelled') * 100.0 /
        COUNT(*),
        2
    ) AS cancellation_rate,
    COUNTIF(FlightStatus = 'Diverted') AS diverted_flights,
    ROUND(
        COUNTIF(FlightStatus = 'Diverted') * 100.0 /
        COUNT(*),
        2
    ) AS diversion_rate
FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
GROUP BY Month, Reporting_Airline
ORDER BY Month, delay_rate DESC;
```

The query returned **168 rows**, representing 12 months across 14 airlines.

### Query 2 – Highest Delay Rate by Airline Each Month

| Month | Airline | Delay Rate |
|---|---|---:|
| January | F9 | 25.98% |
| February | OH | 36.17% |
| March | OH | 25.40% |
| April | F9 | 26.49% |
| May | OH | 31.24% |
| June | F9 | 38.48% |
| July | F9 | 36.00% |
| August | AA | 30.54% |
| September | AA | 20.94% |
| October | B6 | 25.45% |
| November | OH | 24.92% |
| December | B6 | 36.15% |

**Observations:**
- F9 recorded the highest monthly delay rate in four months: January, April, June, and July.
- OH also recorded the highest delay rate in four months: February, March, May, and November.
- B6 recorded the highest delay rate in October and December.
- F9 reached its highest monthly delay rate in June at **38.48%**.

### Query 2 – Highest Cancellation Rate by Airline Each Month

| Month | Airline | Cancellation Rate |
|---|---|---:|
| January | OH | 9.00% |
| February | OH | 10.19% |
| March | OH | 3.96% |
| April | MQ | 2.47% |
| May | OH | 4.53% |
| June | OH | 6.89% |
| July | YX | 8.97% |
| August | OH | 2.59% |
| September | YX | 1.39% |
| October | AS | 2.06% |
| November | MQ | 4.91% |
| December | NK | 3.73% |

**Observations:**
- OH recorded the highest cancellation rate in six months: January, February, March, May, June, and August.
- YX recorded the highest cancellation rate in July at **8.97%** and September at **1.39%**.
- OH recorded the highest individual monthly cancellation rate in February at **10.19%**.

### Query 2 – Highest Diversion Rate by Airline Each Month

| Month | Airline | Diversion Rate |
|---|---|---:|
| January | AS | 0.40% |
| February | G4 | 0.36% |
| March | B6 | 0.50% |
| April | OO | 0.29% |
| May | B6 | 0.54% |
| June | UA | 0.47% |
| July | UA | 0.74% |
| August | AA | 0.51% |
| September | NK | 0.29% |
| October | B6 | 0.35% |
| November | AS | 0.36% |
| December | AS | 0.47% |

**Observations:**
- UA recorded the highest diversion rate in June and July.
- July had the highest individual airline monthly diversion rate, with UA recording **0.74%**.
- B6 recorded the highest diversion rate in March, May, and October.
- AS recorded the highest diversion rate in January, November, and December.

---

## 4. Overall Key Findings

The monthly analysis reveals several important patterns in airline operational performance throughout 2025.

### 1. July Was the Most Disruptive Month for Delays and Diversions

July recorded:
- Highest overall delay rate: **28.89%**
- Highest overall diversion rate: **0.50%**
- Highest number of delayed flights: **177,012**
- Highest number of diverted flights: **3,144**

June also experienced a high delay rate of 28.26%, suggesting that delays were particularly elevated during the middle of the year.

### 2. September Recorded the Best Delay and Cancellation Performance

September had:
- Lowest delay rate: **16.63%**
- Lowest cancellation rate: **0.51%**
- Lowest number of cancelled flights: **2,886**

This indicates comparatively better operational performance during September based on these two metrics.

### 3. Cancellation Patterns Differed from Delay Patterns

January recorded the highest cancellation rate at 3.02%, even though its delay rate was only 18.79%.

November also recorded a relatively high cancellation rate of 2.49%, while its delay rate was 20.56%.

This demonstrates that a month with a relatively moderate delay rate can still experience a higher cancellation rate.

### 4. Some Airlines Repeatedly Recorded the Highest Monthly Delay Rates

F9 and OH each recorded the highest delay rate in four months.

F9 reached its highest monthly delay rate in June at 38.48%, while OH reached 36.17% in February.

These results highlight the importance of monitoring airline-level performance instead of relying only on overall monthly averages.

### 5. Cancellation and Diversion Patterns Varied by Airline

OH recorded the highest cancellation rate in six months, while UA recorded the highest diversion rate in June and July.

This suggests that different airlines experienced different operational disruption patterns throughout the year.

---

## 5. Methodology and Limitations

Several considerations should be taken into account when interpreting these results:

1. **Different denominators:** Delay rate uses eligible flights, while cancellation and diversion rates use total flights. These metrics should not be compared as if they share the same denominator.

2. **Rate versus volume:** A high percentage does not necessarily mean the highest number of affected flights. Airlines with fewer flights may experience more volatile monthly percentages.

3. **Descriptive analysis:** The results identify patterns and differences but do not establish the underlying causes of monthly disruptions.

4. **Seasonality:** Weather conditions and seasonal travel demand may influence airline delays and cancellations. However, this analysis alone cannot confirm that these factors caused the observed 2025 patterns.

5. **Airline comparisons:** Differences in route networks, flight volumes, airport exposure, and operating conditions may influence each airline's results.

---

## 6. Conclusion

The analysis shows that airline operational performance varied considerably throughout 2025.

July was the most disruptive month in terms of flight delays and diversions, while September recorded the lowest delay and cancellation rates.

At the airline level, F9 and OH repeatedly recorded the highest monthly delay rates, while OH frequently recorded the highest cancellation rate. UA stood out for its diversion rate during June and July.

These findings demonstrate why monthly and airline-level analysis is important when evaluating airline operational performance. Looking only at annual averages could hide significant differences between months and individual airlines.

The results can also help identify periods and airlines that may require further investigation into operational disruptions, scheduling, and resource management.

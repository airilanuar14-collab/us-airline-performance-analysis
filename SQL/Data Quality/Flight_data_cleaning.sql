-- Create new table from existing table
CREATE TABLE `projectmodule3-494603.airline_analysis.flights_cleaned` AS
SELECT *
FROM `projectmodule3-494603.airline_analysis.flights_raw`;


-- Check total records from new table
SELECT 
COUNT(*) AS Total_records
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`


-- Check total columns from new table
SELECT
  COUNT(*) AS total_columns
FROM `projectmodule3-494603.airline_analysis.INFORMATION_SCHEMA.COLUMNS`
WHERE Table_name = 'flights_cleaned'


-- Check data types
SELECT
    column_name,
    data_type,
    is_nullable
FROM
    `projectmodule3-494603.airline_analysis.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name = 'flights_cleaned'
ORDER BY
    ordinal_position;


-- Check data standardization
-- Reporting_Airline
SELECT
  COUNTIF(Reporting_Airline != TRIM(Reporting_Airline)) AS edge_spaces,
  COUNTIF(Reporting_Airline = '') AS empty_str,
  COUNTIF(Reporting_Airline = LOWER(Reporting_Airline)
          AND Reporting_Airline != UPPER(Reporting_Airline)) AS lowercase
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- Origin
SELECT
  COUNTIF(Origin != TRIM(Origin)) AS edge_spaces,
  COUNTIF(Origin = '') AS empty_str,
  COUNTIF(Origin = LOWER(Origin)
          AND Origin != UPPER(Origin)) AS lowercase
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- Dest
SELECT
  COUNTIF(Dest != TRIM(Dest)) AS edge_spaces,
  COUNTIF(Dest = '') AS empty_str,
  COUNTIF(Dest = LOWER(Dest)
          AND Origin != UPPER(Dest)) AS lowercase
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- OriginState
SELECT
  COUNTIF(OriginState != TRIM(OriginState)) AS edge_spaces,
  COUNTIF(Origintate = '') AS empty_str,
  COUNTIF(OriginState = LOWER(OriginState)
          AND OriginState != UPPER(OriginState)) AS lowercase
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- DestState
SELECT
  COUNTIF(DestState != TRIM(DestState)) AS edge_spaces,
  COUNTIF(DestState = '') AS empty_str,
  COUNTIF(DestState = LOWER(DestState)
          AND DestState != UPPER(DestState)) AS lowercase
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- CancellationCode
SELECT
  COUNTIF(CancellationCode != TRIM(CancellationCode)) AS edge_spaces,
  COUNTIF(CancellationCode = '') AS empty_str,
  COUNTIF(CancellationCode = LOWER(CancellationCode)
          AND CancellationCode != UPPER(CancellationCode)) AS lowercase
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- Check for the unique values
-- Reporting_Airline
SELECT DISTINCT Reporting_Airline
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- Origin
SELECT DISTINCT Origin
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


SELECT
COUNT(DISTINCT Origin) AS Total_origin
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- Dest
SELECT DISTINCT Dest
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


SELECT
COUNT(DISTINCT Dest) AS Total_Dest
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- OriginState
SELECT DISTINCT OriginState
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- DestState
SELECT DISTINCT DestState
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- CancellationCode
SELECT DISTINCT CancellationCode
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- Date & Time Validation
-- CRSDepTime
SELECT
    COUNT(*) AS total_records,
    COUNTIF(CRSDepTime IS NULL) AS null_records,
    COUNTIF(CRSDepTime < 0) AS negative_records,
    COUNTIF(CRSDepTime > 2359) AS above_2359,
    COUNTIF(MOD(CRSDepTime, 100) >= 60) AS invalid_minutes
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- check records beyond 2359
SELECT *
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`
WHERE CRSDepTime > 2359;


-- CRSArrTime
SELECT
    COUNT(*) AS total_records,
    COUNTIF(CRSArrTime IS NULL) AS null_records,
    COUNTIF(CRSArrTime < 0) AS negative_records,
    COUNTIF(CRSArrTime > 2359) AS above_2359,
    COUNTIF(MOD(CRSArrTime, 100) >= 60) AS invalid_minutes
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- check records beyond 2359
SELECT *
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`
WHERE CRSArrTime > 2359;


-- DepTime
SELECT
    COUNT(*) AS total_records,
    COUNTIF(DepTime IS NULL) AS null_records,
    COUNTIF(DepTime < 0) AS negative_records,
    COUNTIF(DepTime > 2359) AS above_2359,
    COUNTIF(MOD(DepTime, 100) >= 60) AS invalid_minutes
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- check records beyond 2359
SELECT
    DepTime,
    COUNT(*) AS total_records
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`
WHERE DepTime > 2359
GROUP BY DepTime
ORDER BY DepTime;


-- ArrTime
SELECT
    COUNT(*) AS total_records,
    COUNTIF(ArrTime IS NULL) AS null_records,
    COUNTIF(ArrTime < 0) AS negative_records,
    COUNTIF(ArrTime > 2359) AS above_2359,
    COUNTIF(MOD(ArrTime, 100) >= 60) AS invalid_minutes
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`;


-- check records beyond 2359
SELECT
    ArrTime,
    COUNT(*) AS total_records
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`
WHERE ArrTime > 2359
GROUP BY ArrTime
ORDER BY ArrTime;


-- Compare the two tables and ensure that the data copy remains identical to the original table.
SELECT
    'flights_raw' AS tbl,
    COUNT(*) AS n_rows,
    SUM(Cancelled) AS sum_cancelled,
    SUM(Diverted) AS sum_diverted,
    SUM(DepDelay) AS sum_dep_delay,
    SUM(ArrDelay) AS sum_arr_delay,
    BIT_XOR(FARM_FINGERPRINT(TO_JSON_STRING(t))) AS row_checksum
FROM `projectmodule3-494603.airline_analysis.flights_raw` AS t

UNION ALL

SELECT
    'flights_cleaned' AS tbl,
    COUNT(*) AS n_rows,
    SUM(Cancelled) AS sum_cancelled,
    SUM(Diverted) AS sum_diverted,
    SUM(DepDelay) AS sum_dep_delay,
    SUM(ArrDelay) AS sum_arr_delay,
    BIT_XOR(FARM_FINGERPRINT(TO_JSON_STRING(t))) AS row_checksum
FROM `projectmodule3-494603.airline_analysis.flights_cleaned` AS t;


-- Check for Missing Values ​​by Flight Status
SELECT
    Cancelled,
    Diverted,
    COUNT(*) AS total_records,

    COUNTIF(DepTime IS NULL) AS missing_deptime,
    COUNTIF(DepDelay IS NULL) AS missing_depdelay,

    COUNTIF(ArrTime IS NULL) AS missing_arrtime,
    COUNTIF(ArrDelay IS NULL) AS missing_arrdelay,

    COUNTIF(CancellationCode IS NULL) AS missing_cancellation_code

FROM `projectmodule3-494603.airline_analysis.flights_cleaned`

GROUP BY Cancelled, Diverted
ORDER BY Cancelled, Diverted;


-- Check for Missing Values ​​for cancelled flight
SELECT
    COUNT(*) AS cancelled_records,
    COUNTIF(DepTime IS NOT NULL) AS has_deptime,
    COUNTIF(DepDelay IS NOT NULL) AS has_depdelay,
    COUNTIF(DepTime IS NOT NULL AND DepDelay IS NOT NULL)
        AS has_both_departure_values
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`
WHERE Cancelled = 1;


-- Check for Missing Values ​​for diverted flight
SELECT
    COUNT(*) AS diverted_records,
    COUNTIF(ArrTime IS NOT NULL) AS has_arrtime,
    COUNTIF(ArrDelay IS NULL) AS missing_arrdelay,
    COUNTIF(ArrTime IS NOT NULL AND ArrDelay IS NULL)
        AS has_arrtime_but_missing_arrdelay
FROM `projectmodule3-494603.airline_analysis.flights_cleaned`
WHERE Diverted = 1;


-- Create column 'FlightStatus' by create new table from existing table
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


-- Check the record of new column
SELECT
    FlightStatus,
    COUNT(*) AS total_records
FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
GROUP BY FlightStatus
ORDER BY total_records DESC;


-- Duplicate handling
SELECT
    FlightDate,
    Reporting_Airline,
    Flight_Number_Reporting_Airline,
    OriginCityName,
    DestCityName,
    CRSDepTime,
    COUNT(*) AS duplicate_count
FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
GROUP BY
    FlightDate,
    Reporting_Airline,
    Flight_Number_Reporting_Airline,
    OriginCityName,
    DestCityName,
    CRSDepTime
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- Invalid and extreme values
SELECT
    Month,
    COUNTIF(DepDelay > 1440) AS dep_delay_over_24h,
    COUNTIF(ArrDelay > 1440) AS arr_delay_over_24h,
    COUNTIF(DepDelay > 1440 OR ArrDelay > 1440)
        AS unique_flights_over_24h
FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
GROUP BY Month
ORDER BY Month;


-- Check records with a delay exceeding 24 hours.
SELECT
    FlightDate,
    Reporting_Airline,
    Flight_Number_Reporting_Airline,
    Origin,
    Dest,
    CRSDepTime,
    DepTime,
    DepDelay,
    CRSArrTime,
    ArrTime,
    ArrDelay,
    FlightStatus,
    Cancelled,
    Diverted
FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
WHERE DepDelay > 1440
   OR ArrDelay > 1440
ORDER BY
    GREATEST(
        COALESCE(DepDelay, 0),
        COALESCE(ArrDelay, 0)
    ) DESC
LIMIT 30;


-- Test delay consistency with flight time
WITH delay_check AS (
    SELECT
        DepTime,
        ArrTime,
        CRSDepTime,
        CRSArrTime,
        DepDelay,
        ArrDelay,

        MOD(
            CAST(DepDelay AS INT64),
            1440
        ) AS dep_delay_remainder,

        MOD(
            (DIV(DepTime, 100) * 60 + MOD(DepTime, 100))
            - (DIV(CRSDepTime, 100) * 60 + MOD(CRSDepTime, 100))
            + 1440,
            1440
        ) AS dep_clock_difference,

        MOD(
            CAST(ArrDelay AS INT64),
            1440
        ) AS arr_delay_remainder,

        MOD(
            (DIV(ArrTime, 100) * 60 + MOD(ArrTime, 100))
            - (DIV(CRSArrTime, 100) * 60 + MOD(CRSArrTime, 100))
            + 1440,
            1440
        ) AS arr_clock_difference

    FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
    WHERE Cancelled = 0
      AND Diverted = 0
)

SELECT
    COUNTIF(DepDelay > 1440 AND DepTime IS NOT NULL)
        AS dep_records_checked,

    COUNTIF(
        DepDelay > 1440
        AND DepTime IS NOT NULL
        AND dep_delay_remainder = dep_clock_difference
    ) AS dep_clock_matches,

    COUNTIF(
        DepDelay > 1440
        AND DepTime IS NOT NULL
        AND dep_delay_remainder != dep_clock_difference
    ) AS dep_clock_mismatches,

    COUNTIF(ArrDelay > 1440 AND ArrTime IS NOT NULL)
        AS arr_records_checked,

    COUNTIF(
        ArrDelay > 1440
        AND ArrTime IS NOT NULL
        AND arr_delay_remainder = arr_clock_difference
    ) AS arr_clock_matches,

    COUNTIF(
        ArrDelay > 1440
        AND ArrTime IS NOT NULL
        AND arr_delay_remainder != arr_clock_difference
    ) AS arr_clock_mismatches

FROM delay_check;


-- Investigate 5 mismatched records
WITH delay_check AS (
    SELECT
        FlightDate,
        Reporting_Airline,
        Flight_Number_Reporting_Airline,
        Origin,
        Dest,
        DepTime,
        CRSDepTime,
        DepDelay,
        ArrTime,
        CRSArrTime,
        ArrDelay,

        MOD(CAST(DepDelay AS INT64), 1440)
            AS dep_delay_remainder,

        MOD(
            (DIV(DepTime, 100) * 60 + MOD(DepTime, 100))
            - (DIV(CRSDepTime, 100) * 60 + MOD(CRSDepTime, 100))
            + 1440,
            1440
        ) AS dep_clock_difference,

        MOD(CAST(ArrDelay AS INT64), 1440)
            AS arr_delay_remainder,

        MOD(
            (DIV(ArrTime, 100) * 60 + MOD(ArrTime, 100))
            - (DIV(CRSArrTime, 100) * 60 + MOD(CRSArrTime, 100))
            + 1440,
            1440
        ) AS arr_clock_difference

    FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
    WHERE Cancelled = 0
      AND Diverted = 0
)

SELECT
    FlightDate,
    Reporting_Airline,
    Flight_Number_Reporting_Airline,
    Origin,
    Dest,
    'Departure' AS mismatch_type,
    CRSDepTime AS scheduled_time,
    DepTime AS actual_time,
    DepDelay AS recorded_delay,
    dep_delay_remainder AS delay_remainder,
    dep_clock_difference AS clock_difference
FROM delay_check
WHERE DepDelay > 1440
  AND DepTime IS NOT NULL
  AND dep_delay_remainder != dep_clock_difference

UNION ALL

SELECT
    FlightDate,
    Reporting_Airline,
    Flight_Number_Reporting_Airline,
    Origin,
    Dest,
    'Arrival' AS mismatch_type,
    CRSArrTime AS scheduled_time,
    ArrTime AS actual_time,
    ArrDelay AS recorded_delay,
    arr_delay_remainder AS delay_remainder,
    arr_clock_difference AS clock_difference
FROM delay_check
WHERE ArrDelay > 1440
  AND ArrTime IS NOT NULL
  AND arr_delay_remainder != arr_clock_difference

ORDER BY FlightDate;


-- Check for negative and invalid delay values
SELECT
    MIN(DepDelay) AS min_dep_delay,
    MAX(DepDelay) AS max_dep_delay,
    MIN(ArrDelay) AS min_arr_delay,
    MAX(ArrDelay) AS max_arr_delay,

    COUNTIF(DepDelay < -1440) AS dep_early_over_24h,
    COUNTIF(ArrDelay < -1440) AS arr_early_over_24h,

    COUNTIF(DepDelay < 0) AS early_departures,
    COUNTIF(ArrDelay < 0) AS early_arrivals

FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`;


-- Check the Delay Cause value
SELECT
    COUNTIF(CarrierDelay < 0) AS negative_carrier_delay,
    COUNTIF(WeatherDelay < 0) AS negative_weather_delay,
    COUNTIF(NASDelay < 0) AS negative_nas_delay,
    COUNTIF(SecurityDelay < 0) AS negative_security_delay,
    COUNTIF(LateAircraftDelay < 0) AS negative_late_aircraft_delay,

    COUNTIF(CarrierDelay IS NULL) AS null_carrier_delay,
    COUNTIF(WeatherDelay IS NULL) AS null_weather_delay,
    COUNTIF(NASDelay IS NULL) AS null_nas_delay,
    COUNTIF(SecurityDelay IS NULL) AS null_security_delay,
    COUNTIF(LateAircraftDelay IS NULL) AS null_late_aircraft_delay

FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`;


-- Semak NULL berdasarkan FlightStatus
SELECT
    FlightStatus,
    COUNT(*) AS total_flights,

    COUNTIF(CarrierDelay IS NULL)
        AS null_carrier_delay,

    COUNTIF(WeatherDelay IS NULL)
        AS null_weather_delay,

    COUNTIF(NASDelay IS NULL)
        AS null_nas_delay,

    COUNTIF(SecurityDelay IS NULL)
        AS null_security_delay,

    COUNTIF(LateAircraftDelay IS NULL)
        AS null_late_aircraft_delay,

    COUNTIF(
        CarrierDelay IS NOT NULL
        OR WeatherDelay IS NOT NULL
        OR NASDelay IS NOT NULL
        OR SecurityDelay IS NOT NULL
        OR LateAircraftDelay IS NOT NULL
    ) AS flights_with_delay_cause_data

FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`
GROUP BY FlightStatus
ORDER BY FlightStatus;


-- Check flight status consistency
SELECT
    COUNTIF(
        FlightStatus = 'Cancelled'
        AND Cancelled != 1
    ) AS invalid_cancelled_status,

    COUNTIF(
        FlightStatus = 'Diverted'
        AND Diverted != 1
    ) AS invalid_diverted_status,

    COUNTIF(
        FlightStatus = 'Delayed'
        AND (ArrDelay IS NULL OR ArrDelay < 15)
    ) AS invalid_delayed_status,

    COUNTIF(
        FlightStatus = 'On Time'
        AND (ArrDelay IS NULL OR ArrDelay >= 15)
    ) AS invalid_ontime_status,

    COUNTIF(
        FlightStatus = 'Unknown'
        AND ArrDelay IS NOT NULL
    ) AS invalid_unknown_status,

    COUNTIF(
        Cancelled = 1 AND Diverted = 1
    ) AS cancelled_and_diverted
FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`;


-- Final Data Validation
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT FlightDate) AS unique_flight_dates,

    COUNTIF(FlightStatus = 'On Time') AS on_time,
    COUNTIF(FlightStatus = 'Delayed') AS delayed,
    COUNTIF(FlightStatus = 'Cancelled') AS cancelled,
    COUNTIF(FlightStatus = 'Diverted') AS diverted,
    COUNTIF(FlightStatus = 'Unknown') AS unknown

FROM `projectmodule3-494603.airline_analysis.flights_cleaned_v2`;


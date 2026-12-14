{{
    config(
        materialized='table'
    )
}}

WITH date_spine AS (
       {{ dbt.date_spine(
            'day',
            "DATE('2020-01-01')",
            "DATE('2035-01-01')"
        ) 
       }}
)

SELECT
    CAST(date_day AS DATE) AS date_day
FROM date_spine
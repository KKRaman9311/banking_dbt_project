{{
    config(
        materialized='table'
    )
}}

With dates as(
    SELECT
        DISTINCT transcation_date AS full_date
        FROM
        {{ ref('stg_transactions') }}
)

SELECT
    CAST(DATE_FORMAT(full_date, 'yyyyMMdd') as INT) AS date_key,
    full_date,
    DAY(full_date) AS day,
    MONTH(full_date) AS month,
    DATE_FORMAT(full_date, 'MMMM') AS month_name,
    QUARTER(full_date) AS quarter,
    YEAR(full_date) as year,
    DATE_FORMAT(full_date, 'EEEE') as day_name
FROM 
    dates
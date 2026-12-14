{{
    config(
        materialized='incremental',
        unique_key='customer_id',
        incremental_strategy='merge'
    )
}}

WITH customer_rownum_cte AS (

    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY change_timestamp DESC source_sequence DESC
        ) AS rn

    FROM {{ source('raw_banking', 'raw_customer_cdc') }}

    {% if is_incremental() %}

   WHERE change_timestamp >= (
            SELECT MAX(change_timestamp) - INTERVAL 30 MINUTES
            FROM {{ this }})
    {% endif %}
)

SELECT
    customer_id,
    customer_name,
    city,
    operation,
    change_timestamp,

    CASE
        WHEN operation = 'DELETE' THEN TRUE
        ELSE FALSE
    END AS is_deleted

FROM customer_rownum_cte
WHERE rn = 1
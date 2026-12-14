{{
    config(
         materialized='table'
    )
}}
with customer_versions  as (select *,
       row_number()
       over(
        partition by customer_id 
        order by dbt_valid_from 
       ) as version_number
 from {{ ref('snap_customers') }} )

select 
    {{ dbt_utils.generate_surrogate_key(['customer_id','dbt_valid_from']) }} as customer_key,
    customer_id,
    customer_name,
    city,
    status,
    case
        when version_number = 1 then '1900-01-01'
        else cast(dbt_valid_from as date) 
    end as effective_from,
    cast(dbt_valid_to as date) AS effective_to,
    CASE
        WHEN dbt_valid_to IS NULL THEN TRUE
        ELSE FALSE
    END AS is_current
from
    customer_versions
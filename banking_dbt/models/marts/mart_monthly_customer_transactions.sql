{{
    config(
          materialized='table'
    )
}}

select
    dc.customer_id,
    dc.customer_name,
    dd.year,
    dd.month,
    sum(
        case 
            when ft.transaction_status = 'SUCCESS' then ft.amount
            else 0 end
        ) as successful_amount,
    sum(
        case
            when ft.transaction_status = 'SUCCESS' and ft.transaction_type = 'DEPOSIT' then  ft.amount
            else 0 end
    ) as deposit_amount,
    sum(
        case
            when ft.transaction_status = 'SUCCESS' and ft.transaction_type = 'WITHDRAWAL' then  ft.amount
            else 0 end
    ) as withdrawal_amount,
    SUM(
    CASE
        WHEN ft.transaction_status = 'SUCCESS' THEN 1
        ELSE 0
    END
    ) AS successful_transaction_count,
    sum(
        case
            when ft.transaction_status = 'FAILED' then 1
            else 0 end
    ) as failed_count
    
    from 
       {{ ref('fct_transactions') }} as ft
    join {{ ref('dim_customers') }} as dc
    on
    ft.customer_key = dc.customer_key
    join {{ ref('dim_date') }} as dd
    on
    ft.date_key = dd.date_key
    group by
    dc.customer_id,
    dc.customer_name,
    dd.year,
    dd.month
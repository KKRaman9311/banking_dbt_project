{{
    config(
         materialized='table'
    )
}}

select 
     da.branch_name,
     dd.year,
     dd.month,
     sum(
        case 
            when ft.transaction_status = 'SUCCESS' then 1
            else 0
        end    
     ) as successful_transaction_count,
     sum(
        case 
            when ft.transaction_status = 'SUCCESS' then ft.amount
            else 0
        end  
     ) as successful_transaction_amount,
     sum(
        case 
            when ft.transaction_status = 'FAILED' then 1
            else 0
        end    
     ) as failed_transaction_count
    from 
     {{ ref('fct_transactions') }} as ft
     join 
     {{ ref('dim_accounts') }} as da
     on 
     ft.account_key = da.account_key
     join
     {{ ref('dim_date') }} as dd
     on
     ft.date_key = dd.date_key
     group by
     da.branch_name,
     dd.year,
     dd.month
     
{{
    config(
         materialized='table'
    )
}}
select 
    dc.customer_id,
    dc.customer_name,
    dc.city,
    count(da.account_id)  as total_number_of_account,
    coalesce(sum(
        case
            when da.account_status = 'OPEN' then 1
            else 0
        end
    ), 0)as number_of_open_account,
    coalesce(sum(
        da.current_balance
    ), 0)as total_account_balance,
    coalesce(sum(
        case
            when da.account_type = 'SAVINGS' then 1
            else 0
        end
    ), 0) as saving_account_count,
    coalesce(sum(
        case
            when da.account_type = 'CURRENT' then 1
            else 0
        end
    ), 0) as current_account_count
    from
    {{ ref('dim_customers') }} as dc
    left join
    {{ ref('dim_accounts') }} as da
    on
    dc.customer_id = da.customer_id
    where
    dc.is_current = true
    group by
    dc.customer_id,
    dc.customer_name,
    dc.city
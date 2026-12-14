{{
    config(
         materialized='table'
    )
}}

select
t.transaction_id,
tc.customer_key,
ta.account_key,
td.date_key,
t.transcation_date,
t.transaction_type,
t.amount,
t.transaction_status,
CASE
    WHEN t.transaction_status = 'SUCCESS' then 1
    else 0 end as is_successful,
CASE
    WHEN t.transaction_status = 'FAILED' then 1
    else 0 end as is_failed
from
{{ ref('stg_transactions') }} as t
left join
{{ ref('dim_accounts') }} as ta
on
t.account_id = ta.account_id
left join 
{{ ref('dim_customers') }} as tc
on
ta.customer_id = tc.customer_id
and
cast(t.transcation_date as date) >= cast(tc.effective_from as date)
and 
(
    tc.is_current = TRUE
    or
    cast(t.transcation_date as date) < cast(tc.effective_to as date)
)

left join
{{ ref('dim_date') }} as td
on
t.transcation_date = td.full_date
{{
    config(
        materialized='incremental',
        unique_key='transaction_id',
        incremental_strategy='merge'
    )
}}

select 
    *
    from
    {{ ref('stg_transactions') }} 
{% if is_incremental() %}
 where transcation_date >= DATE_SUB((select max('transcation_date') from {{ this }}),3)
{% endif %}
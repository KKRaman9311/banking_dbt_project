select 
    *
    from
    {{ ref('stg_transactions') }} 
{% if is_incremental() %}
 where transcation_date > coalesce((select max('transcation_date') from {{ this }}), '1900-01-01')
{% endif %}
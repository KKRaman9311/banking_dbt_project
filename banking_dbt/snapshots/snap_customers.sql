{% snapshot snap_customers %}

{{
    config(
        target_schema = 'snapshots',
        unique_key = 'customer_id',
        strategy = 'check',
        check_cols = ['customer_name', 'city', 'status']
    )
}}

select 
    customer_id,
    customer_name,
    city,
    status
from
    {{ ref('stg_customers') }}


{% endsnapshot %}
select 
    customer_id,
    customer_key,
    effective_from,
    effective_to
    from {{ ref('dim_customers') }}
    where
        effective_to IS NOT NULL
        AND  effective_to  <= effective_from
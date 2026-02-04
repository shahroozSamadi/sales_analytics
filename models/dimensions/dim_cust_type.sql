{{ config(materialized='table') }}

with cust_type as (

    select distinct
        custtype,
        cust_type_description,
        source_key
    from {{ ref('stg_cust_type') }}

)

select
    -- Surrogate Key (primary key of dimension)
    {{ dbt_utils.generate_surrogate_key(['custtype', 'source_key']) }} as cust_type_key,

    -- Business Keys
    custtype as cust_type_id,
    source_key,

    -- Descriptive Attributes
    cust_type_description

from cust_type

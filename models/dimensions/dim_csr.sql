{{ config(materialized='table') }}

with csr as (

    select distinct
        csr_id,
        csr_name,
        source_key
    from {{ ref('stg_csr') }}

)

select
    -- Surrogate Key (primary key of dimension)
    {{ dbt_utils.generate_surrogate_key(['csr_id', 'source_key']) }} as csr_key,

    -- Business Keys
    csr_id,
    source_key,

    -- Descriptive Attributes
    csr_name

from csr

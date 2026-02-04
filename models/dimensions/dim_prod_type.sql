{{ config(materialized='table') }}

with base as (

    select
        trim(BOTH ' ' FROM prodtype) as prod_type_id,
        nullIf(trim(BOTH ' ' FROM prod_type_description), '') as prod_type_description,
        source_key
    from {{ ref('stg_prod_type') }}
    where nullIf(trim(BOTH ' ' FROM prodtype), '') is not null

),

dedup as (

    -- Ensure 1 row per (prod_type_id, source_key)
    select
        prod_type_id,
        source_key,
        anyHeavy(prod_type_description) as prod_type_description
    from base
    group by
        prod_type_id,
        source_key

)

select
    -- Surrogate Key (primary key of dimension)
    {{ dbt_utils.generate_surrogate_key(['prod_type_id', 'source_key']) }} as prod_type_key,

    -- Business Keys
    prod_type_id,
    source_key,

    -- Descriptive Attributes
    prod_type_description

from dedup

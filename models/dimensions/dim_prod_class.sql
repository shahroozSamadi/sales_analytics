{{ config(materialized='table') }}

with base as (

    select
        trim(BOTH ' ' FROM prodclass) as prod_class_id,
        nullIf(trim(BOTH ' ' FROM prodclass_description), '') as prod_class_description,
        source_key
    from {{ ref('stg_prod_class') }}
    where nullIf(trim(BOTH ' ' FROM prodclass), '') is not null

),

dedup as (

    -- Ensure 1 row per (prod_class_id, source_key)
    select
        prod_class_id,
        source_key,
        anyHeavy(prod_class_description) as prod_class_description
    from base
    group by
        prod_class_id,
        source_key

)

select
    -- Surrogate Key (primary key of dimension)
    {{ dbt_utils.generate_surrogate_key(['prod_class_id', 'source_key']) }} as prod_class_key,

    -- Business Keys
    prod_class_id,
    source_key,

    -- Descriptive Attributes
    prod_class_description

from dedup

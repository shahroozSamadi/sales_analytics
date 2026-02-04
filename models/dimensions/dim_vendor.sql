{{ config(materialized='table') }}

with base as (

    select
        trim(BOTH ' ' FROM vendor_id) as vendor_id,
        nullIf(trim(BOTH ' ' FROM vendor_name), '') as vendor_name,
        source_key
    from {{ ref('stg_vendor') }}
    where nullIf(trim(BOTH ' ' FROM vendor_id), '') is not null

),

dedup as (

    -- Ensure 1 row per (vendor_id, source_key)
    select
        vendor_id,
        source_key,
        anyHeavy(vendor_name) as vendor_name
    from base
    group by
        vendor_id,
        source_key

)

select
    -- Surrogate Key (primary key of dimension)
    {{ dbt_utils.generate_surrogate_key(['vendor_id', 'source_key']) }} as vendor_key,

    -- Business Keys
    vendor_id,
    source_key,

    -- Descriptive Attributes
    vendor_name

from dedup

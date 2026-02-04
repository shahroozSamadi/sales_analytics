{{ config(materialized='table') }}

with base as (

    select
        trim(BOTH ' ' FROM warehouse_id) as warehouse_id,
        nullIf(trim(BOTH ' ' FROM warehouse_name), '') as warehouse_name,
        source_key
    from {{ ref('stg_warehouse') }}
    where nullIf(trim(BOTH ' ' FROM warehouse_id), '') is not null

),

dedup as (

    -- Ensure 1 row per (warehouse_id, source_key)
    select
        warehouse_id,
        source_key,
        anyHeavy(warehouse_name) as warehouse_name
    from base
    group by
        warehouse_id,
        source_key

)

select
    -- Surrogate Key (primary key of dimension)
    {{ dbt_utils.generate_surrogate_key(['warehouse_id', 'source_key']) }} as warehouse_key,

    -- Business Keys
    warehouse_id,
    source_key,

    -- Descriptive Attributes
    warehouse_name

from dedup

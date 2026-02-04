{{ config(materialized='table') }}

with base as (

    select
        trim(BOTH ' ' FROM operator_id)          as operator_id,
        nullIf(trim(BOTH ' ' FROM operator_name), '') as operator_name,
        nullIf(trim(BOTH ' ' FROM operator_company), '') as operator_company,
        source_key
    from {{ ref('stg_operator') }}
    where nullIf(trim(BOTH ' ' FROM operator_id), '') is not null

),

dedup as (

    -- Ensure exactly 1 row per (operator_id, source_key)
    select
        operator_id,
        source_key,

        -- deterministic representative values if duplicates exist
        anyHeavy(operator_name)    as operator_name,
        anyHeavy(operator_company) as operator_company

    from base
    group by
        operator_id,
        source_key

)

select
    -- Surrogate Key (primary key of dimension)
    {{ dbt_utils.generate_surrogate_key(['operator_id', 'source_key']) }} as operator_key,

    -- Business Keys
    operator_id,
    source_key,

    -- Descriptive Attributes
    operator_name,
    operator_company

from dedup

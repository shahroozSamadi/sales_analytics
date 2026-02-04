{{ config(materialized='table') }}

with base as (

    select
        trim(BOTH ' ' FROM salesperson_id) as salesperson_id,
        nullIf(trim(BOTH ' ' FROM salesperson_name), '') as salesperson_name,
        source_key
    from {{ ref('stg_salesperson') }}
    where nullIf(trim(BOTH ' ' FROM salesperson_id), '') is not null

),

dedup as (

    -- Ensure 1 row per (salesperson_id, source_key)
    select
        salesperson_id,
        source_key,
        anyHeavy(salesperson_name) as salesperson_name
    from base
    group by
        salesperson_id,
        source_key

)

select
    -- Surrogate Key (primary key of dimension)
    {{ dbt_utils.generate_surrogate_key(['salesperson_id', 'source_key']) }} as salesperson_key,

    -- Business Keys
    salesperson_id,
    source_key,

    -- Descriptive Attributes
    salesperson_name

from dedup

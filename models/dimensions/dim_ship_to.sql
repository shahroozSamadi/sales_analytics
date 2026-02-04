{{ config(materialized='table') }}

with base as (

    select
        trim(BOTH ' ' FROM customer_id)          as customer_id,
        trim(BOTH ' ' FROM ship_to_code)         as ship_to_code,
        nullIf(trim(BOTH ' ' FROM ship_to_name), '') as ship_to_name,
        nullIf(trim(BOTH ' ' FROM zipcode), '')  as zipcode,
        nullIf(trim(BOTH ' ' FROM state), '')    as state,
        nullIf(trim(BOTH ' ' FROM salesperson_code), '') as salesperson_code,
        nullIf(trim(BOTH ' ' FROM default_company), '')  as default_company,
        nullIf(trim(BOTH ' ' FROM default_warehouse), '') as default_warehouse,
        nullIf(trim(BOTH ' ' FROM active_flag), '') as active_flag,
        source_key
    from {{ ref('stg_ship_to') }}
    where
        nullIf(trim(BOTH ' ' FROM customer_id), '') is not null
        and nullIf(trim(BOTH ' ' FROM ship_to_code), '') is not null

),

dedup as (

    -- Ensure 1 row per (customer_id, ship_to_code, source_key)
    select
        customer_id,
        ship_to_code,
        source_key,

        anyHeavy(ship_to_name)       as ship_to_name,
        anyHeavy(zipcode)            as zipcode,
        anyHeavy(state)              as state,
        anyHeavy(salesperson_code)   as salesperson_code,
        anyHeavy(default_company)    as default_company,
        anyHeavy(default_warehouse)  as default_warehouse,
        anyHeavy(active_flag)        as active_flag

    from base
    group by
        customer_id,
        ship_to_code,
        source_key

)

select
    -- Surrogate Key (primary key of dimension)
    {{ dbt_utils.generate_surrogate_key(['customer_id', 'ship_to_code', 'source_key']) }} as ship_to_key,

    -- Business Keys
    customer_id,
    ship_to_code,
    source_key,

    -- Descriptive Attributes
    ship_to_name,
    zipcode,
    state,
    salesperson_code,
    default_company,
    default_warehouse,
    active_flag

from dedup

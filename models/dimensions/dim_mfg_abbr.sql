{{ config(materialized='table') }}

with mfg as (

    select distinct
        mfgabbr,
        manufacturer_name,
        source_key
    from {{ ref('stg_mfg_abbr') }}

)

select
    -- Surrogate Key (primary key of dimension)
    {{ dbt_utils.generate_surrogate_key(['mfgabbr', 'source_key']) }} as mfg_key,

    -- Business Keys
    mfgabbr as mfg_abbr,
    source_key,

    -- Descriptive Attributes
    manufacturer_name

from mfg

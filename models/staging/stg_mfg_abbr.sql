{{ config(materialized='view') }}

-- Manufacturer abbreviation reference (TPH + XLP)

with tph as (
    select
        mfgabbr,
        name as manufacturer_name,
        'TPH' as source_key
    FROM {{ source('stg_com_tph', 'mfg_abbr') }}
     WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
),

xlp as (
    select
        mfgabbr,
        name as manufacturer_name,
        'XLP' as source_key
    FROM {{ source('stg_com_xlp', 'mfg_abbr') }}
       WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
)

select * from tph
union all
select * from xlp

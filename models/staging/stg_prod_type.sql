{{ config(materialized='view') }}

-- Product Type reference (TPH + XLP)

with tph as (
    select
        prodtype,
        description as prod_type_description,
        'TPH' as source_key
    FROM {{ source('stg_com_tph', 'prod_type') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
),

xlp as (
    select
        prodtype,
        description as prod_type_description,
        'XLP' as source_key
    FROM {{ source('stg_com_xlp', 'prod_type') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
)

select * from tph
union all
select * from xlp

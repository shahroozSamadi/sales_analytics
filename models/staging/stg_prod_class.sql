{{ config(materialized='view') }}

-- Product Class reference table (TPH + XLP)

with tph as (
    select
        prodclass,
        description as prodclass_description,
        'TPH' as source_key
    FROM {{ source('stg_com_tph', 'prod_class') }}
        WHERE _peerdb_is_deleted = 0
        AND _cdatasync_deleted = 0
),

xlp as (
    select
        prodclass,
        description as prodclass_description,
        'XLP' as source_key
    FROM {{ source('stg_com_xlp', 'prod_class') }}
        WHERE _peerdb_is_deleted = 0
        AND _cdatasync_deleted = 0
)

select * from tph
union all
select * from xlp

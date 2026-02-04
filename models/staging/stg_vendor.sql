{{ config(materialized='view') }}

with tph as (
    select
        vendornumber  as vendor_id,
        name          as vendor_name,
        'TPH'         as source_key
    FROM {{ source('stg_com_tph', 'vend_mast') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
),

xlp as (
    select
        vendornumber  as vendor_id,
        name          as vendor_name,
        'XLP'         as source_key
    FROM {{ source('stg_com_xlp', 'vend_mast') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
)

select * from tph
union all
select * from xlp

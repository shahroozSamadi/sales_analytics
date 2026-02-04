{{ config(materialized='view') }}

with tph as (
    select
        operator      as operator_id,
        name          as operator_name,
        company       as operator_company,
        'TPH'         as source_key
    FROM {{ source('stg_com_tph', 'operator') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
),

xlp as (
    select
        operator      as operator_id,
        name          as operator_name,
        company       as operator_company,
        'XLP'         as source_key
    FROM {{ source('stg_com_xlp', 'operator') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
)

select * from tph
union all
select * from xlp

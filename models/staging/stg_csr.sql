{{ config(materialized='view') }}

with tph as (
    select
        csr        as csr_id,
        csrname    as csr_name,
        'TPH'      as source_key
    FROM {{ source('stg_com_tph', 'csr') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
),

xlp as (
    select
        csr        as csr_id,
        csrname    as csr_name,
        'XLP'      as source_key
    FROM {{ source('stg_com_xlp', 'csr') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
)

select * from tph
union all
select * from xlp

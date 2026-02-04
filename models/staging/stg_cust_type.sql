{{ config(materialized='view') }}

-- Customer Type reference (TPH + XLP)

with tph as (
    select
        custtype,
        description as cust_type_description,
        'TPH' as source_key
    FROM {{ source('stg_com_tph', 'cust_type') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
),

xlp as (
    select
        custtype,
        description as cust_type_description,
        'XLP' as source_key
    FROM {{ source('stg_com_xlp', 'cust_type') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
)

select * from tph
union all
select * from xlp

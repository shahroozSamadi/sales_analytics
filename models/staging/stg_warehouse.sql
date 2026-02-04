{{ config(materialized='view') }}

with tph as (
    select
        warehousenumber as warehouse_id,
        name            as warehouse_name,
        'TPH'           as source_key
    FROM {{ source('stg_com_tph', 'warehouse') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
),

xlp as (
    select
        warehousenumber as warehouse_id,
        name            as warehouse_name,
        'XLP'           as source_key
    FROM {{ source('stg_com_xlp', 'warehouse') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
)

select * from tph
union all
select * from xlp

{{ config(materialized='view') }}

with tph as (
    select
        salespersoncode  as salesperson_id,
        name              as salesperson_name,
        'TPH'             as source_key
    FROM {{ source('stg_com_tph', 'salesman') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
),

xlp as (
    select
        salespersoncode  as salesperson_id,
        name              as salesperson_name,
        'XLP'             as source_key
    FROM {{ source('stg_com_xlp', 'salesman') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
)

select * from tph
union all
select * from xlp

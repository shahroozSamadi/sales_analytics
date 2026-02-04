{{ config(materialized='view') }}

with tph as (
    select
        intcust        as customer_id,
        shiptocode     as ship_to_code,
        shiptoname     as ship_to_name,
        zipcode,
        state,
        salesperson    as salesperson_code,
        defaultcompany as default_company,
        defaultwarehouse as default_warehouse,
        activeind      as active_flag,
        'TPH'          as source_key
    FROM {{ source('stg_com_tph', 'ship_to') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
),

xlp as (
    select
        intcust        as customer_id,
        shiptocode     as ship_to_code,
        shiptoname     as ship_to_name,
        zipcode,
        state,
        salesperson    as salesperson_code,
        defaultcompany as default_company,
        defaultwarehouse as default_warehouse,
        activeind      as active_flag,
        'XLP'          as source_key
    FROM {{ source('stg_com_xlp', 'ship_to') }}
        WHERE _peerdb_is_deleted = 0
      AND _cdatasync_deleted = 0
)

select * from tph
union all
select * from xlp

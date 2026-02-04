{{ config(materialized='view') }}

select
    intprod,
    exprod,
    alternateprodno,
    description1,
    description2,
    createdate,
    mfgabbr,
    listprice,
    newlistprice,
    newlistpricedate,
    coreprice,
    newcoreprice,
    newcorecost,
    pricingclass,
    prodclass,
    prodtype,
    supersededby,
    corecost,
    globalabccode,
    primaryvendor,
    primaryvendorcost,
    poum,
    poummult,
    'TPH' as source_key
from {{ source('stg_com_tph', 'prod_mast_glob') }}
where _peerdb_is_deleted = 0
  and _cdatasync_deleted = 0

union all

select
    intprod,
    exprod,
    alternateprodno,
    description1,
    description2,
    createdate,
    mfgabbr,
    listprice,
    newlistprice,
    newlistpricedate,
    coreprice,
    newcoreprice,
    newcorecost,
    pricingclass,
    prodclass,
    prodtype,
    supersededby,
    corecost,
    globalabccode,
    primaryvendor,
    primaryvendorcost,
    poum,
    poummult,
    'XLP' as source_key
from {{ source('stg_com_xlp', 'prod_mast_glob') }}
where _peerdb_is_deleted = 0
  and _cdatasync_deleted = 0

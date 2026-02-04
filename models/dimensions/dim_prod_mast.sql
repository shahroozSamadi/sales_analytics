{{ config(materialized='table') }}

select
    -- Surrogate Key (PK)
    {{ dbt_utils.generate_surrogate_key(['intprod', 'source_key']) }} as product_key,

    -- Business Keys
    intprod,
    source_key,

    -- Identifiers / descriptions
    exprod,
    alternateprodno,
    description1,
    description2,

    -- Attributes
    createdate,
    mfgabbr,
    pricingclass,
    prodclass,
    prodtype,
    globalabccode,
    supersededby,

    -- Pricing / core
    listprice,
    newlistprice,
    newlistpricedate,
    coreprice,
    newcoreprice,
    newcorecost,
    corecost,

    -- Vendor / purchasing
    primaryvendor,
    primaryvendorcost,
    poum,
    poummult

from (

    -- Normalize + dedupe to 1 row per (intprod, source_key)
    select
        trimBoth(intprod, ' ') as intprod,
        toString(source_key) as source_key,

        anyHeavy(nullIf(trimBoth(exprod, ' '), '')) as exprod,
        anyHeavy(nullIf(trimBoth(alternateprodno, ' '), '')) as alternateprodno,
        anyHeavy(nullIf(trimBoth(description1, ' '), '')) as description1,
        anyHeavy(nullIf(trimBoth(description2, ' '), '')) as description2,

        anyHeavy(createdate) as createdate,
        anyHeavy(nullIf(trimBoth(mfgabbr, ' '), '')) as mfgabbr,

        anyHeavy(listprice) as listprice,
        anyHeavy(newlistprice) as newlistprice,
        anyHeavy(newlistpricedate) as newlistpricedate,
        anyHeavy(coreprice) as coreprice,
        anyHeavy(newcoreprice) as newcoreprice,
        anyHeavy(newcorecost) as newcorecost,
        anyHeavy(corecost) as corecost,

        anyHeavy(nullIf(trimBoth(pricingclass, ' '), '')) as pricingclass,
        anyHeavy(nullIf(trimBoth(prodclass, ' '), '')) as prodclass,
        anyHeavy(nullIf(trimBoth(prodtype, ' '), '')) as prodtype,

        anyHeavy(nullIf(trimBoth(supersededby, ' '), '')) as supersededby,
        anyHeavy(nullIf(trimBoth(globalabccode, ' '), '')) as globalabccode,

        anyHeavy(nullIf(trimBoth(primaryvendor, ' '), '')) as primaryvendor,
        anyHeavy(primaryvendorcost) as primaryvendorcost,

        anyHeavy(nullIf(trimBoth(poum, ' '), '')) as poum,
        anyHeavy(poummult) as poummult

    from {{ ref('stg_prod_mast_glob') }}
    where nullIf(trimBoth(intprod, ' '), '') is not null
    group by
        intprod,
        source_key

) p

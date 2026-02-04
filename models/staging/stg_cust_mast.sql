{{ config(materialized='view') }}

-- Customer Master (TPH + XLP)

with tph as (
    select
        intcust              as customer_id,
        extcust              as external_customer_id,
        mastacct             as master_account_id,
        custname             as customer_name,
        addressline1         as address_1,
        addressline2         as address_2,
        addressline3         as address_3,
        city,
        state,
        zipcode,
        createdate           as create_date,
        companyid            as company_id,
        salesman             as salesman_id,
        custclass            as customer_class,
        custtype             as customer_type,
        defaultshiptocode    as default_ship_to_code,
        codind               as cod_indicator,
        creditmethod,
        creditlimit,
        termscode            as terms_code,
        taxable              as taxable_indicator,
        taxjurisdiction,
        taxexemptnumber      as tax_exempt_number,
        statementtype,
        specialinstructions,
        arbalance,
        lastordernumber      as last_order_number,
        lastorderdate        as last_order_date,
        listpricelevel,
        standardpricelevel,
        familypriceplan,
        userdefinedfield1,
        userdefinedfield2,
        userdefinedfield3,
        userdefinedfield4,
        userdefinedfield5,
        lastpaymentamount,
        statementtypetable,
        owningcompany,
        collector,
        mastacctname         as master_account_name,
        activeind            as active_indicator,
        csr                  as csr_id,
        userdefinedfield6,
        userdefinedfield7,
        userdefinedfield8,
        userdefinedfield9,
        userdefinedfield10,
        userdefinedfield11,
        userdefinedfield12,
        userdefinedfield13,
        userdefinedfield14,
        userdefinedfield15,
        userdefinedfield16,
        userdefinedfield17,
        userdefinedfield18,
        userdefinedfield19,
        userdefinedfield20,
        'TPH'                as source_key
    FROM {{ source('stg_com_tph', 'cust_mast') }}
        WHERE _peerdb_is_deleted = 0
        AND _cdatasync_deleted = 0
        AND custname IS NOT NULL
        AND trim(BOTH ' ' FROM custname) NOT IN ('', '0')
        AND lower(trim(custname)) <> 'blank'

),

xlp as (
    select
        intcust              as customer_id,
        extcust              as external_customer_id,
        mastacct             as master_account_id,
        custname             as customer_name,
        addressline1         as address_1,
        addressline2         as address_2,
        addressline3         as address_3,
        city,
        state,
        zipcode,
        createdate           as create_date,
        companyid            as company_id,
        salesman             as salesman_id,
        custclass            as customer_class,
        custtype             as customer_type,
        defaultshiptocode    as default_ship_to_code,
        codind               as cod_indicator,
        creditmethod,
        creditlimit,
        termscode            as terms_code,
        taxable              as taxable_indicator,
        taxjurisdiction,
        taxexemptnumber      as tax_exempt_number,
        statementtype,
        specialinstructions,
        arbalance,
        lastordernumber      as last_order_number,
        lastorderdate        as last_order_date,
        listpricelevel,
        standardpricelevel,
        familypriceplan,
        userdefinedfield1,
        userdefinedfield2,
        userdefinedfield3,
        userdefinedfield4,
        userdefinedfield5,
        lastpaymentamount,
        statementtypetable,
        owningcompany,
        collector,
        mastacctname         as master_account_name,
        activeind            as active_indicator,
        csr                  as csr_id,
        userdefinedfield6,
        userdefinedfield7,
        userdefinedfield8,
        userdefinedfield9,
        userdefinedfield10,
        userdefinedfield11,
        userdefinedfield12,
        userdefinedfield13,
        userdefinedfield14,
        userdefinedfield15,
        userdefinedfield16,
        userdefinedfield17,
        userdefinedfield18,
        userdefinedfield19,
        userdefinedfield20,
        'XLP'                as source_key
     FROM {{ source('stg_com_xlp', 'cust_mast') }}
        WHERE _peerdb_is_deleted = 0
        AND _cdatasync_deleted = 0
        AND custname IS NOT NULL
        AND trim(BOTH ' ' FROM custname) NOT IN ('', '0')
        AND lower(trim(custname)) <> 'blank'
)

select * from tph
union all
select * from xlp

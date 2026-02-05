{{ config(materialized='table') }}

select
    -- Fact primary key (matches uniqueness grain)
    {{ dbt_utils.generate_surrogate_key([
        'x.release_number',
        'x.line_number',
        'x.source_key',
        'x.invoice_date'
    ]) }} as release_line_key,

    -- transaction identifiers
    x.release_number,
    x.line_number,
    x.source_key as source_key,
    x.invoice_number,
    x.order_number,
    x.company_number,

    -- dates
    x.invoice_date,
    x.order_date,
    x.ship_date,
    x.due_date,
    x.original_order_date,

    -- product / classification
    x.internal_product,
    p.exprod as sku,
    x.external_product,
    left(x.external_product, 3) as line,
    mfg.manufacturer_name as line_description,

    p.prodtype,
    pt.prod_type_description,
    x.product_class,
    pc.prod_class_description,

    -- other natural keys
    x.header_customer_id as customer_id,
    x.vendor_number,
    x.line_warehouse,
    x.shipto_code,
    x.csr as csr_id,
    x.header_operator as operator_id,
    x.salesman as salesperson_id,

    -- ===== descriptive attributes from dimensions (NEW) =====
    v.vendor_name as vendor_name,

    w.warehouse_name as warehouse_name,

    s.ship_to_name as ship_to_name,
    s.state as ship_to_state,
    s.zipcode as ship_to_zipcode,

    csr.csr_name as csr_name,

    op.operator_name as operator_name,
    op.operator_company as operator_company,

    sm.salesperson_name as salesperson_name,

    -- measures (quantities)
    x.ordered_quantity,
    x.open_quantity,
    x.invoiced_quantity,
    x.in_pick_quantity,
    x.cancelled_quantity,
    x.verified_short_quantity,
    x.credit_quantity,
    x.core_credit_quantity,
    x.available_quantity,
    x.on_dock_quantity,
    x.source_po_quantity,
    x.quantity_multiplier,

    -- measures (money) - raw
    x.unit_price,
    x.unit_cost,
    x.extended_price,
    x.release_line_listprice,
    x.po_cost,

    x.core_price,
    x.core_cost,
    x.avg_core_cost,
    x.extended_core_cost,
    x.extended_core_price,

    x.line_tax_amount,
    x.gst_line_tax_amount,
    x.gl_cost,
    x.extended_gl_cost,

    x.merchandise_amount,
    x.invoice_cost,
    x.tax_amount,
    x.total_invoice_amount,
    x.cash_discount_amount,
    x.total_discount_amount,

    -- calculated measures
    multiIf(
        ifNull(x.line_tnx_type, '') = 'C', 0,
        ifNull(x.line_tnx_type, '') in ('W', 'N', 'R'),
            round((-x.invoiced_quantity) * ifNull(x.quantity_multiplier, 1), 0),
        round(x.invoiced_quantity * ifNull(x.quantity_multiplier, 1), 0)
    ) as qtyship,

    round(x.invoiced_quantity * ifNull(x.unit_cost, 0), 2) as extcost,
    x.extended_price as extendedprice,
    round(x.invoiced_quantity * ifNull(x.unit_price, 0), 2) as extsales,
    round(x.invoiced_quantity * (ifNull(x.unit_price, 0) - ifNull(x.unit_cost, 0)), 2) as gp,

    -- status-specific quantities
    toInt32(
        round(
            if(
                ((ifNull(x.unit_cost, 0) + ifNull(x.core_cost, 0)) > 1)
                and (ifNull(x.line_tnx_type, '') = 'S'),
                round(x.invoiced_quantity * ifNull(x.quantity_multiplier, 1), 0),
                0
            ),
            0
        )
    ) as grosstty,

    toInt32(
        round(
            if(
                ((ifNull(-x.unit_cost, 0) + ifNull(x.core_cost, 0)) > 1)
                and (ifNull(x.line_tnx_type, '') in ('W', 'F')),
                round((-x.invoiced_quantity) * ifNull(x.quantity_multiplier, 1), 0),
                0
            ),
            0
        )
    ) as defectqty,

    toInt32(
        round(
            if(
                ((ifNull(-x.unit_cost, 0) + ifNull(x.core_cost, 0)) > 1)
                and (ifNull(x.line_tnx_type, '') = 'N'),
                round((-x.invoiced_quantity) * ifNull(x.quantity_multiplier, 1), 0),
                0
            ),
            0
        )
    ) as newqty,

    -- flags / slicers
    x.return_indicator,
    x.taxable_indicator,
    x.kit_indicator,
    x.drop_ship_indicator,
    x.price_indicator,
    x.price_source,
    x.price_level,
    x.discount_percentage,
    x.commission_percentage,
    x.order_status,
    x.order_type,
    x.transaction_code,

    -- other attributes
    x.unit_of_measure,
    x.pricing_bundle_code,
    x.vehicle_year,
    x.vehicle_make,
    x.vehicle_model,
    x.engine_type,
    x.warehouse_location

from {{ ref('int_release_transactions') }} x

-- product
left join {{ ref('dim_prod_mast') }} p
    on p.intprod = x.internal_product
   and p.source_key = x.source_key

-- product type
left join {{ ref('dim_prod_type') }} pt
    on pt.prod_type_id = p.prodtype
   and pt.source_key = x.source_key

-- vendor
left join {{ ref('dim_vendor') }} v
    on v.vendor_id = x.vendor_number
   and v.source_key = x.source_key

-- warehouse
left join {{ ref('dim_warehouse') }} w
    on w.warehouse_id = x.company_number
   and w.source_key = x.source_key

-- ship-to
left join {{ ref('dim_ship_to') }} s
    on s.customer_id = x.header_customer_id
   and s.ship_to_code = x.shipto_code
   and s.source_key = x.source_key

-- csr
left join {{ ref('dim_csr') }} csr
    on csr.csr_id = x.csr
   and csr.source_key = x.source_key

-- mfg (line code from external product)
left join {{ ref('dim_mfg_abbr') }} mfg
    on mfg.mfg_abbr = left(x.external_product, 3)
   and mfg.source_key = x.source_key

-- operator
left join {{ ref('dim_operator') }} op
    on op.operator_id = x.header_operator
   and op.source_key = x.source_key

-- salesperson
left join {{ ref('dim_salesperson') }} sm
    on sm.salesperson_id = x.salesman
   and sm.source_key = x.source_key

-- product class
left join {{ ref('dim_prod_class') }} pc
    on pc.prod_class_id = x.product_class
   and pc.source_key = x.source_key

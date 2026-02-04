{{ config(materialized='table') }}

{#-
  Configure your date range using dbt vars:
    var('date_dim_start') = '2020-01-01'
    var('date_dim_end')   = '2035-12-31'

  If you don’t set vars, it defaults to a safe range.
-#}

{% set start_date = var('date_dim_start', '2020-01-01') %}
{% set end_date   = var('date_dim_end',   '2035-12-31') %}

with bounds as (
    select
        toDate('{{ start_date }}') as start_date,
        toDate('{{ end_date }}')   as end_date,
        dateDiff('day', toDate('{{ start_date }}'), toDate('{{ end_date }}')) as num_days
),

dates as (
    select
        addDays((select start_date from bounds), number) as date_day
    from system.numbers
    where number <= (select num_days from bounds)
)

select
    -- Surrogate date key (YYYYMMDD) - great for BI tools and joins
    toUInt32(toYYYYMMDD(date_day)) as date_key,

    -- The actual date
    toDate(date_day) as date_day,

    -- Common calendar attributes
    toUInt16(toYear(date_day)) as year,
    toUInt8(toQuarter(date_day)) as quarter,
    toUInt8(toMonth(date_day)) as month,
    toUInt8(toDayOfMonth(date_day)) as day_of_month,
    toUInt8(toDayOfWeek(date_day)) as day_of_week,     -- 1=Mon .. 7=Sun
    toUInt16(toISOWeek(date_day)) as iso_week,

    -- Labels (string)
    formatDateTime(date_day, '%Y-%m') as year_month,
    formatDateTime(date_day, '%b %Y') as month_name_year,
    formatDateTime(date_day, '%W') as day_name,

    -- Period start dates (useful for grouping)
    toStartOfWeek(date_day, 1) as week_start_date,     -- Monday start
    toStartOfMonth(date_day) as month_start_date,
    toStartOfQuarter(date_day) as quarter_start_date,
    toStartOfYear(date_day) as year_start_date,

    -- Flags
    (day_of_week in (6,7)) as is_weekend

from dates
order by date_day

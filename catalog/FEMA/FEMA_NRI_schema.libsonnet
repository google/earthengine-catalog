local ee_const = import 'earthengine_const.libsonnet';
local units = import 'units.libsonnet';

local core_columns = [
  {
    name: 'NRI_ID',
    description: 'National Risk Index unique identifier (T followed by 11-digit Census Tract FIPS code).',
    type: ee_const.var_type.string,
  },
  {
    name: 'STATE',
    description: 'State or territory name.',
    type: ee_const.var_type.string,
  },
  {
    name: 'STATEABBRV',
    description: 'Two-letter state or territory postal abbreviation.',
    type: ee_const.var_type.string,
  },
  {
    name: 'STATEFIPS',
    description: 'Two-digit state or territory FIPS code (leading zeros preserved).',
    type: ee_const.var_type.string,
  },
  {
    name: 'COUNTY',
    description: 'County or county-equivalent name.',
    type: ee_const.var_type.string,
  },
  {
    name: 'COUNTYTYPE',
    description: 'County or county-equivalent type (e.g., County, Parish, Borough, Planning Region).',
    type: ee_const.var_type.string,
  },
  {
    name: 'COUNTYFIPS',
    description: 'Three-digit county FIPS code.',
    type: ee_const.var_type.string,
  },
  {
    name: 'STCOFIPS',
    description: 'Five-digit state-county FIPS code.',
    type: ee_const.var_type.string,
  },
  {
    name: 'TRACT',
    description: 'Six-digit Census Tract code.',
    type: ee_const.var_type.string,
  },
  {
    name: 'TRACTFIPS',
    description: 'Eleven-digit Census Tract FIPS code.',
    type: ee_const.var_type.string,
  },
  {
    name: 'POPULATION',
    description: 'Total Census Tract population (2020 U.S. Census).',
    type: ee_const.var_type.int,
  },
  {
    name: 'BUILDVALUE',
    description: 'Total building valuation exposed to natural hazards (USD).',
    type: ee_const.var_type.int,
  },
  {
    name: 'AGRIVALUE',
    description: 'Total agricultural valuation (crops and livestock) exposed to natural hazards (USD).',
    type: ee_const.var_type.int,
  },
  {
    name: 'AREA',
    description: 'Total geographic area of the Census Tract (square miles).',
    type: ee_const.var_type.double,
  },
  {
    name: 'RISK_VALUE',
    description: 'Composite National Risk Index value combining Expected Annual Loss and Community Risk Factor (USD).',
    type: ee_const.var_type.double,
  },
  {
    name: 'RISK_SCORE',
    description: 'Composite National Risk Index score (national percentile, 0-100).',
    type: ee_const.var_type.double,
  },
  {
    name: 'RISK_RATNG',
    description: 'Composite National Risk Index qualitative rating (Very Low to Very High, No Rating, or Insufficient Data).',
    type: ee_const.var_type.string,
  },
  {
    name: 'RISK_SPCTL',
    description: 'Composite National Risk Index within-state percentile (0-100).',
    type: ee_const.var_type.double,
  },
  {
    name: 'EAL_SCORE',
    description: 'Composite Expected Annual Loss score (national percentile, 0-100).',
    type: ee_const.var_type.double,
  },
  {
    name: 'EAL_RATNG',
    description: 'Composite Expected Annual Loss qualitative rating.',
    type: ee_const.var_type.string,
  },
  {
    name: 'EAL_SPCTL',
    description: 'Composite Expected Annual Loss within-state percentile (0-100).',
    type: ee_const.var_type.double,
  },
  {
    name: 'EAL_VALT',
    description: 'Composite Expected Annual Loss total across buildings, population equivalence, and agriculture (USD).',
    type: ee_const.var_type.double,
  },
  {
    name: 'EAL_VALB',
    description: 'Composite Expected Annual Loss for buildings (USD).',
    type: ee_const.var_type.double,
  },
  {
    name: 'EAL_VALP',
    description: 'Composite Expected Annual Loss for population (estimated fatalities and injuries per year).',
    type: ee_const.var_type.double,
  },
  {
    name: 'EAL_VALPE',
    description: 'Composite Expected Annual Loss for population expressed in monetary equivalence (USD).',
    type: ee_const.var_type.double,
  },
  {
    name: 'EAL_VALA',
    description: 'Composite Expected Annual Loss for agriculture (USD).',
    type: ee_const.var_type.double,
  },
  {
    name: 'ALR_VALB',
    description: 'Composite Expected Annual Loss Rate for buildings (proportion of building value lost per year).',
    type: ee_const.var_type.double,
  },
  {
    name: 'ALR_VALP',
    description: 'Composite Expected Annual Loss Rate for population (proportion of population impacted per year).',
    type: ee_const.var_type.double,
  },
  {
    name: 'ALR_VALA',
    description: 'Composite Expected Annual Loss Rate for agriculture (proportion of agricultural value lost per year).',
    type: ee_const.var_type.double,
  },
  {
    name: 'ALR_NPCTL',
    description: 'Composite Expected Annual Loss Rate national percentile (0-100).',
    type: ee_const.var_type.double,
  },
  {
    name: 'ALR_VRA_NPCTL',
    description: 'Social Vulnerability and Community Resilience Adjusted Expected Annual Loss Rate national percentile (0-100).',
    type: ee_const.var_type.double,
  },
  {
    name: 'SOVI_SCORE',
    description: 'Social Vulnerability score derived from the U.S. Census Bureau Community Resilience Estimates Social Vulnerability Measure (CRE-SVM) (national percentile, 0-100).',
    type: ee_const.var_type.double,
  },
  {
    name: 'SOVI_RATNG',
    description: 'Social Vulnerability qualitative rating.',
    type: ee_const.var_type.string,
  },
  {
    name: 'SOVI_SPCTL',
    description: 'Social Vulnerability within-state percentile (0-100).',
    type: ee_const.var_type.double,
  },
  {
    name: 'RESL_SCORE',
    description: 'Community Resilience score derived from FEMA-modified University of South Carolina HVRI Baseline Resilience Indicators for Communities (BRIC) (national percentile, 0-100).',
    type: ee_const.var_type.double,
  },
  {
    name: 'RESL_RATNG',
    description: 'Community Resilience qualitative rating.',
    type: ee_const.var_type.string,
  },
  {
    name: 'RESL_SPCTL',
    description: 'Community Resilience within-state percentile (0-100).',
    type: ee_const.var_type.double,
  },
  {
    name: 'RESL_VALUE',
    description: 'Community Resilience raw composite value.',
    type: ee_const.var_type.double,
  },
  {
    name: 'CRF_VALUE',
    description: 'Community Risk Factor scaling factor derived from Social Vulnerability and Community Resilience.',
    type: ee_const.var_type.double,
  },
];

local trailing_columns = [
  {
    name: 'NRI_VER',
    description: 'National Risk Index release version label (e.g., December 2025).',
    type: ee_const.var_type.string,
  },
  {
    name: 'Shape_Length',
    description: 'Source polygon perimeter length in native EPSG:3857 planar units.',
    type: ee_const.var_type.double,
    units: units.meter,
  },
  {
    name: 'Shape_Area',
    description: 'Source polygon area in native EPSG:3857 planar units.',
    type: ee_const.var_type.double,
    units: units.square_m,
  },
];

// All 18 natural hazards in official NRI v1.20 column order, with exact
// applicability flags and live Earth Engine inferred types.
local hazards = [
  {
    prefix: 'AVLN',
    name: 'Avalanche',
    has_b: true,
    has_p: true,
    has_a: false,
    int_metrics: ['EVNTS'],
    empty_events: false,
  },
  {
    prefix: 'CFLD',
    name: 'Coastal Flooding',
    has_b: true,
    has_p: true,
    has_a: false,
    int_metrics: [],
    empty_events: true,
  },
  {
    prefix: 'CWAV',
    name: 'Cold Wave',
    has_b: true,
    has_p: true,
    has_a: true,
    int_metrics: [],
    empty_events: false,
  },
  {
    prefix: 'DRGT',
    name: 'Drought',
    has_b: false,
    has_p: false,
    has_a: true,
    int_metrics: ['EVNTS'],
    empty_events: false,
  },
  {
    prefix: 'ERQK',
    name: 'Earthquake',
    has_b: true,
    has_p: true,
    has_a: false,
    int_metrics: ['EXPP', 'EXPPE'],
    empty_events: true,
  },
  {
    prefix: 'HAIL',
    name: 'Hail',
    has_b: true,
    has_p: true,
    has_a: true,
    int_metrics: ['EXPB', 'EXPP', 'EXPPE', 'EXPA', 'EXPT'],
    empty_events: false,
  },
  {
    prefix: 'HRCN',
    name: 'Hurricane',
    has_b: true,
    has_p: true,
    has_a: true,
    int_metrics: ['EVNTS'],
    empty_events: false,
  },
  {
    prefix: 'HWAV',
    name: 'Heat Wave',
    has_b: true,
    has_p: true,
    has_a: true,
    int_metrics: [],
    empty_events: false,
  },
  {
    prefix: 'IFLD',
    name: 'Inland Flooding',
    has_b: true,
    has_p: true,
    has_a: true,
    int_metrics: ['EVNTS'],
    empty_events: false,
  },
  {
    prefix: 'ISTM',
    name: 'Ice Storm',
    has_b: true,
    has_p: true,
    has_a: false,
    int_metrics: ['EVNTS'],
    empty_events: false,
  },
  {
    prefix: 'LNDS',
    name: 'Landslide',
    has_b: true,
    has_p: true,
    has_a: false,
    int_metrics: ['EVNTS'],
    empty_events: false,
  },
  {
    prefix: 'LTNG',
    name: 'Lightning',
    has_b: true,
    has_p: true,
    has_a: false,
    int_metrics: ['EXPB', 'EXPP', 'EXPPE', 'EXPT'],
    empty_events: false,
  },
  {
    prefix: 'SWND',
    name: 'Strong Wind',
    has_b: true,
    has_p: true,
    has_a: true,
    int_metrics: ['EVNTS', 'EXPB', 'EXPP', 'EXPPE', 'EXPA', 'EXPT'],
    empty_events: false,
  },
  {
    prefix: 'TRND',
    name: 'Tornado',
    has_b: true,
    has_p: true,
    has_a: true,
    int_metrics: ['EVNTS', 'EXPB', 'EXPP', 'EXPPE', 'EXPA', 'EXPT'],
    empty_events: false,
  },
  {
    prefix: 'TSUN',
    name: 'Tsunami',
    has_b: true,
    has_p: true,
    has_a: false,
    int_metrics: ['EVNTS'],
    empty_events: false,
  },
  {
    prefix: 'VLCN',
    name: 'Volcanic Activity',
    has_b: true,
    has_p: true,
    has_a: false,
    int_metrics: ['EVNTS'],
    empty_events: false,
  },
  {
    prefix: 'WFIR',
    name: 'Wildfire',
    has_b: true,
    has_p: true,
    has_a: true,
    int_metrics: [],
    empty_events: true,
  },
  {
    prefix: 'WNTW',
    name: 'Winter Weather',
    has_b: true,
    has_p: true,
    has_a: true,
    int_metrics: [],
    empty_events: false,
  },
];

local hazard_metrics = [
  {
    suffix: 'EVNTS',
    group: 'all',
    desc: 'Number of Events',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'AFREQ',
    group: 'all',
    desc: 'Annualized Frequency (events or annual probability per year)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'EXP_AREA',
    group: 'all',
    desc: 'Exposure - Impacted Area (square miles)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'EXPB',
    group: 'b',
    desc: 'Exposure - Building Value (USD)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'EXPP',
    group: 'p',
    desc: 'Exposure - Population (people)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'EXPPE',
    group: 'p',
    desc: 'Exposure - Population Equivalence (USD)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'EXPA',
    group: 'a',
    desc: 'Exposure - Agriculture Value (USD)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'EXPT',
    group: 'all',
    desc: 'Exposure - Total Value (USD)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'HLRB',
    group: 'b',
    desc: 'Historic Loss Ratio - Buildings',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'HLRP',
    group: 'p',
    desc: 'Historic Loss Ratio - Population',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'HLRA',
    group: 'a',
    desc: 'Historic Loss Ratio - Agriculture',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'HLRR',
    group: 'all',
    desc: 'Historic Loss Ratio - Total Rating',
    default_type: ee_const.var_type.string,
  },
  {
    suffix: 'EALB',
    group: 'b',
    desc: 'Expected Annual Loss - Building Value (USD)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'EALP',
    group: 'p',
    desc: 'Expected Annual Loss - Population (people)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'EALPE',
    group: 'p',
    desc: 'Expected Annual Loss - Population Equivalence (USD)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'EALA',
    group: 'a',
    desc: 'Expected Annual Loss - Agriculture Value (USD)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'EALT',
    group: 'all',
    desc: 'Expected Annual Loss - Total (USD)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'EALS',
    group: 'all',
    desc: 'Expected Annual Loss Score (national percentile, 0-100)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'EALR',
    group: 'all',
    desc: 'Expected Annual Loss Rating',
    default_type: ee_const.var_type.string,
  },
  {
    suffix: 'ALRB',
    group: 'b',
    desc: 'Expected Annual Loss Rate - Building',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'ALRP',
    group: 'p',
    desc: 'Expected Annual Loss Rate - Population',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'ALRA',
    group: 'a',
    desc: 'Expected Annual Loss Rate - Agriculture',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'ALR_NPCTL',
    group: 'all',
    desc: 'Expected Annual Loss Rate - National Percentile (0-100)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'RISKV',
    group: 'all',
    desc: 'Hazard Type Risk Index Value (USD)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'RISKS',
    group: 'all',
    desc: 'Hazard Type Risk Index Score (national percentile, 0-100)',
    default_type: ee_const.var_type.double,
  },
  {
    suffix: 'RISKR',
    group: 'all',
    desc: 'Hazard Type Risk Index Rating',
    default_type: ee_const.var_type.string,
  },
];

local metric_applies(h, m) =
  m.group == 'all' ||
  (m.group == 'b' && h.has_b) ||
  (m.group == 'p' && h.has_p) ||
  (m.group == 'a' && h.has_a);

local metric_type(h, m) =
  if std.member(h.int_metrics, m.suffix) then ee_const.var_type.int
  else m.default_type;

local metric_desc(h, m) =
  if m.suffix == 'EVNTS' && h.empty_events then
    h.name + ' - ' + m.desc + ' (unpopulated in v1.20; probabilistic hazard model).'
  else
    h.name + ' - ' + m.desc + '.';

{
  schema: core_columns + std.flattenArrays([
    [
      {
        name: h.prefix + '_' + m.suffix,
        description: metric_desc(h, m),
        type: metric_type(h, m),
      }
      for m in hazard_metrics
      if metric_applies(h, m)
    ]
    for h in hazards
  ]) + trailing_columns,
}

local id = 'TIGER/2020/Tracts_DHC';
local versions = import 'versions.libsonnet';
local version_table = import 'TIGER_Tracts_DP1_versions.libsonnet';

local subdir = 'TIGER';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';
local units = import 'units.libsonnet';

local license = spdx.proprietary;

local version_config = versions(subdir, version_table, id);
local version = version_config.version;

local basename = std.strReplace(id, '/', '_');
local base_filename = basename + '.json';
local self_ee_catalog_url = ee_const.ee_catalog_url + basename;

{
  stac_version: ee_const.stac_version,
  type: ee_const.stac_type.collection,
  stac_extensions: [
    ee_const.ext_sci,
    ee_const.ext_ver,
  ],
  id: id,
  title: 'TIGER: US Census Tracts 2020 DHC',
  version: version,
  'gee:type': ee_const.gee_type.table,
  description: |||
    The United States Census Bureau did not publish a pre-joined 2020 Decennial
    Census Demographic Profile 1 shapefile (equivalent to `TIGER2010DP1`). This
    table joins 2020 Decennial Census Demographic and Housing Characteristics
    (DHC) bulk summary tables onto `TIGER/2020/TRACT` boundaries by 11-digit
    `GEOID`. There are 85,528 polygon features covering the 50 states, the
    District of Columbia, Puerto Rico, and the four Island Areas (American
    Samoa, Guam, the Commonwealth of the Northern Mariana Islands, and the U.S.
    Virgin Islands).

    Because this dataset uses 2020 Census tract delineations, Connecticut
    retains its 8 legacy counties rather than the 9 Planning Regions used in
    post-2022 TIGER releases.

    Selected DHC tables align to the `TIGER/2010/Tracts_DP1` field list
    (`H1`, `H3`, `H4`, `H5`, `H8`, `P1`, `P3`, `P4`, `P5`, `P6`, `P12`, `P13`,
    `P16`, `P17`, `P19`, `P20`, `P21`, and `PCT16`), plus seven group quarters
    summary columns (`GQ_TOTAL`, `GQ_INST`, `GQ_INST_M`, `GQ_INST_F`,
    `GQ_NINS`, `GQ_NINS_M`, `GQ_NINS_F`) derived from table `P18` (`P28` in
    Island Areas). Derived 2010 DP1 ratios can be computed directly from these
    counts, such as average household size (`H8_001N / H3_002N`), homeowner
    vacancy rate (`100 * H5_004N / (H4_002N + H4_003N + H5_005N + H5_004N)`),
    and rental vacancy rate (`100 * H5_002N / (H4_004N + H5_003N + H5_002N)`).
    Compared to 2010 DP1, the 2020 DHC tract release does not include
    detailed Asian/NHPI subgroups, Mexican/Puerto Rican/Cuban origin, average
    family size (`DPSF17`), population by tenure (`DPSF22`), or average
    household size by tenure (`DPSF23`).

    **Island Areas note:** The 176 mainland-only DHC columns (`P3`, `P4`, `P5`,
    `P6`, `P12`, `P16`, `P17`, `P19`, `P20`, `P21`, and `PCT16`) are `NULL` for
    all 133 tracts in the four Island Areas due to lack of matching granular
    tables in the Island Areas DHC release. Only the 28 harmonized core columns
    (`H1`, `H3`, `H4`, `H5`, `H8`, `P1`, `P13` mapped from Island Areas `P9`,
    and `GQ_*` mapped from Island Areas `P28`) are populated there. In Guam,
    tracts `66010952800` and `66010953500` are omitted from `gu2020.dhc.zip`,
    so only `H1_001N` (from `gu2020.h1.dhc.zip`) is populated for those two
    tracts and the other 203 DHC columns are `NULL`.

    For technical details, see the
    [2020 TIGER/Line technical documentation](https://www2.census.gov/geo/pdfs/maps-data/data/tiger/tgrshp2020/TGRSHP2020_TechDoc.pdf)
    and the
    [2020 DHC data directory](https://www2.census.gov/programs-surveys/decennial/2020/data/demographic-and-housing-characteristics-file/).
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    ee.link.example(id, subdir, basename + '_FeatureView'),
    {
      rel: ee_const.rel.source,
      href: 'https://www2.census.gov/programs-surveys/decennial/2020/data/demographic-and-housing-characteristics-file/',
    },
    {
      rel: ee_const.rel.source,
      href: 'https://www2.census.gov/programs-surveys/decennial/2020/data/island-areas/',
    },
    {
      rel: ee_const.rel.source,
      href: 'https://www2.census.gov/geo/tiger/TIGER2020/TRACT/',
    },
  ] + version_config.version_links,
  'gee:categories': ['infrastructure-boundaries'],
  keywords: [
    'census',
    'demographic',
    'human',
    'social',
    'tiger',
    'us',
  ],
  providers: [
    ee.producer_provider('United States Census Bureau', 'https://www.census.gov/data/tables/2023/dec/2020-census-dhc.html'),
    ee.host_provider(self_ee_catalog_url),
  ],
  extent: ee.extent(-179.231086, -14.601813, 179.859681, 71.439786,
                    '2020-01-01T00:00:00Z', '2021-01-01T00:00:00Z'),
  summaries: {
    'gee:schema': [
      {
        name: 'ALAND',
        description: 'Land area',
        type: ee_const.var_type.double,
        units: units.square_m,
      },
      {
        name: 'AWATER',
        description: 'Water area',
        type: ee_const.var_type.double,
        units: units.square_m,
      },
      {
        name: 'COUNTYFP',
        description: 'County FIPS code',
        type: ee_const.var_type.string,
      },
      {
        name: 'FUNCSTAT',
        description: 'Functional status (S = Statistical)',
        type: ee_const.var_type.string,
      },
      {
        name: 'GEOID',
        description: 'Census tract identifier; a concatenation of state FIPS code, county FIPS code, and census tract code',
        type: ee_const.var_type.string,
      },
      {
        name: 'INTPTLAT',
        description: 'Internal point latitude',
        type: ee_const.var_type.string,
      },
      {
        name: 'INTPTLON',
        description: 'Internal point longitude',
        type: ee_const.var_type.string,
      },
      {
        name: 'MTFCC',
        description: 'MAF/TIGER feature classification code',
        type: ee_const.var_type.string,
      },
      {
        name: 'NAME',
        description: '2020 Census tract name: the census tract code converted to an integer or integer plus 2-character decimal if the last two characters are not both zeros',
        type: ee_const.var_type.string,
      },
      {
        name: 'NAMELSAD',
        description: 'Full legal/statistical area description and census tract name',
        type: ee_const.var_type.string,
      },
      {
        name: 'STATEFP',
        description: 'State FIPS code',
        type: ee_const.var_type.string,
      },
      {
        name: 'TRACTCE',
        description: 'Census tract code',
        type: ee_const.var_type.string,
      },
      {
        name: 'H1_001N',
        description: 'HOUSING UNITS: Total',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H3_001N',
        description: 'OCCUPANCY STATUS: Total (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H3_002N',
        description: 'OCCUPANCY STATUS: Occupied (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H3_003N',
        description: 'OCCUPANCY STATUS: Vacant (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H4_001N',
        description: 'TENURE: Total (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H4_002N',
        description: 'TENURE: Owned with a mortgage or a loan (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H4_003N',
        description: 'TENURE: Owned free and clear (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H4_004N',
        description: 'TENURE: Renter occupied (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H5_001N',
        description: 'VACANCY STATUS: Total (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H5_002N',
        description: 'VACANCY STATUS: For rent (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H5_003N',
        description: 'VACANCY STATUS: Rented, not occupied (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H5_004N',
        description: 'VACANCY STATUS: For sale only (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H5_005N',
        description: 'VACANCY STATUS: Sold, not occupied (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H5_006N',
        description: 'VACANCY STATUS: For seasonal, recreational, or occasional use (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H5_007N',
        description: 'VACANCY STATUS: For migrant workers (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H5_008N',
        description: 'VACANCY STATUS: Other vacant (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'H8_001N',
        description: 'TOTAL POPULATION IN OCCUPIED HOUSING UNITS: Total (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P1_001N',
        description: 'TOTAL POPULATION: Total (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P3_001N',
        description: 'RACE: Total (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P3_002N',
        description: 'RACE: White alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P3_003N',
        description: 'RACE: Black or African American alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P3_004N',
        description: 'RACE: American Indian and Alaska Native alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P3_005N',
        description: 'RACE: Asian alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P3_006N',
        description: 'RACE: Native Hawaiian and Other Pacific Islander alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P3_007N',
        description: 'RACE: Some Other Race alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P3_008N',
        description: 'RACE: Two or More Races (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P4_001N',
        description: 'HISPANIC OR LATINO ORIGIN: Total (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P4_002N',
        description: 'HISPANIC OR LATINO ORIGIN: Not Hispanic or Latino (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P4_003N',
        description: 'HISPANIC OR LATINO ORIGIN: Hispanic or Latino (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_001N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Total (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_002N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Not Hispanic or Latino (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_003N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Not Hispanic or Latino; White alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_004N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Not Hispanic or Latino; Black or African American alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_005N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Not Hispanic or Latino; American Indian and Alaska Native alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_006N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Not Hispanic or Latino; Asian alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_007N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Not Hispanic or Latino; Native Hawaiian and Other Pacific Islander alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_008N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Not Hispanic or Latino; Some Other Race alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_009N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Not Hispanic or Latino; Two or More Races (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_010N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Hispanic or Latino (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_011N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Hispanic or Latino; White alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_012N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Hispanic or Latino; Black or African American alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_013N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Hispanic or Latino; American Indian and Alaska Native alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_014N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Hispanic or Latino; Asian alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_015N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Hispanic or Latino; Native Hawaiian and Other Pacific Islander alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_016N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Hispanic or Latino; Some Other Race alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P5_017N',
        description: 'HISPANIC OR LATINO ORIGIN BY RACE: Hispanic or Latino; Two or More Races (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P6_001N',
        description: 'RACE (TOTAL RACES TALLIED): Total races tallied (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P6_002N',
        description: 'RACE (TOTAL RACES TALLIED): Total races tallied; White alone or in combination with one or more other races (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P6_003N',
        description: 'RACE (TOTAL RACES TALLIED): Total races tallied; Black or African American alone or in combination with one or more other races (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P6_004N',
        description: 'RACE (TOTAL RACES TALLIED): Total races tallied; American Indian and Alaska Native alone or in combination with one or more other races (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P6_005N',
        description: 'RACE (TOTAL RACES TALLIED): Total races tallied; Asian alone or in combination with one or more other races (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P6_006N',
        description: 'RACE (TOTAL RACES TALLIED): Total races tallied; Native Hawaiian and Other Pacific Islander alone or in combination with one or more other races (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P6_007N',
        description: 'RACE (TOTAL RACES TALLIED): Total races tallied; Some Other Race alone or in combination with one or more other races (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_001N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Total (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_002N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_003N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; Under 5 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_004N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 5 to 9 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_005N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 10 to 14 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_006N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 15 to 17 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_007N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 18 and 19 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_008N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 20 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_009N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 21 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_010N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 22 to 24 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_011N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 25 to 29 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_012N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 30 to 34 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_013N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 35 to 39 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_014N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 40 to 44 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_015N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 45 to 49 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_016N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 50 to 54 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_017N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 55 to 59 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_018N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 60 and 61 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_019N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 62 to 64 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_020N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 65 and 66 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_021N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 67 to 69 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_022N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 70 to 74 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_023N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 75 to 79 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_024N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 80 to 84 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_025N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Male; 85 years and over (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_026N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_027N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; Under 5 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_028N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 5 to 9 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_029N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 10 to 14 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_030N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 15 to 17 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_031N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 18 and 19 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_032N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 20 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_033N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 21 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_034N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 22 to 24 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_035N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 25 to 29 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_036N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 30 to 34 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_037N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 35 to 39 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_038N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 40 to 44 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_039N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 45 to 49 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_040N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 50 to 54 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_041N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 55 to 59 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_042N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 60 and 61 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_043N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 62 to 64 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_044N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 65 and 66 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_045N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 67 to 69 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_046N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 70 to 74 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_047N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 75 to 79 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_048N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 80 to 84 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P12_049N',
        description: 'SEX BY AGE FOR SELECTED AGE CATEGORIES: Female; 85 years and over (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P13_001N',
        description: 'MEDIAN AGE BY SEX: Median age; Both sexes (mapped from P9 in Island Areas; NULL when the corresponding population is zero or suppressed, and for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.double,
        units: units.year,
      },
      {
        name: 'P13_002N',
        description: 'MEDIAN AGE BY SEX: Median age; Male (mapped from P9 in Island Areas; NULL when the corresponding population is zero or suppressed, and for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.double,
        units: units.year,
      },
      {
        name: 'P13_003N',
        description: 'MEDIAN AGE BY SEX: Median age; Female (mapped from P9 in Island Areas; NULL when the corresponding population is zero or suppressed, and for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.double,
        units: units.year,
      },
      {
        name: 'P16_001N',
        description: 'HOUSEHOLD TYPE: Total (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P16_002N',
        description: 'HOUSEHOLD TYPE: Family households (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P16_003N',
        description: 'HOUSEHOLD TYPE: Family households; Married couple family (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P16_004N',
        description: 'HOUSEHOLD TYPE: Family households; Other family (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P16_005N',
        description: 'HOUSEHOLD TYPE: Family households; Other family; Male householder, no spouse present (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P16_006N',
        description: 'HOUSEHOLD TYPE: Family households; Other family; Female householder, no spouse present (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P16_007N',
        description: 'HOUSEHOLD TYPE: Nonfamily households (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P16_008N',
        description: 'HOUSEHOLD TYPE: Nonfamily households; Householder living alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P16_009N',
        description: 'HOUSEHOLD TYPE: Nonfamily households; Householder not living alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_001N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: Total (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_002N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_003N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Householder (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_004N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Householder; Male (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_005N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Householder; Male; Living alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_006N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Householder; Male; Not living alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_007N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Householder; Female (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_008N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Householder; Female; Living alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_009N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Householder; Female; Not living alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_010N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Opposite-sex spouse (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_011N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Same-sex spouse (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_012N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Opposite-sex unmarried partner (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_013N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Same-sex unmarried partner (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_014N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Biological child (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_015N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Biological child; Under 18 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_016N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Adopted child (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_017N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Adopted child; Under 18 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_018N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Stepchild (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_019N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Stepchild; Under 18 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_020N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Grandchild (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_021N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Grandchild; Under 18 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_022N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Brother or sister (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_023N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Parent (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_024N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Parent-in-law (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_025N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Son-in-law or daughter-in-law (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_026N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Other relatives (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_027N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Foster child (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_028N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In households; Other nonrelatives (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_029N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In group quarters (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_030N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In group quarters; Institutionalized population (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P17_031N',
        description: 'HOUSEHOLD TYPE (INCLUDING LIVING ALONE) BY RELATIONSHIP: In group quarters; Noninstitutionalized population (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P19_001N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE 65 YEARS AND OVER, HOUSEHOLD SIZE, AND HOUSEHOLD TYPE: Total (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P19_002N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE 65 YEARS AND OVER, HOUSEHOLD SIZE, AND HOUSEHOLD TYPE: Households with one or more people 65 years and over (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P19_003N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE 65 YEARS AND OVER, HOUSEHOLD SIZE, AND HOUSEHOLD TYPE: Households with one or more people 65 years and over; 1-person household (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P19_004N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE 65 YEARS AND OVER, HOUSEHOLD SIZE, AND HOUSEHOLD TYPE: Households with one or more people 65 years and over; 2-or-more-person household (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P19_005N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE 65 YEARS AND OVER, HOUSEHOLD SIZE, AND HOUSEHOLD TYPE: Households with one or more people 65 years and over; 2-or-more-person household; Family households (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P19_006N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE 65 YEARS AND OVER, HOUSEHOLD SIZE, AND HOUSEHOLD TYPE: Households with one or more people 65 years and over; 2-or-more-person household; Nonfamily households (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P19_007N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE 65 YEARS AND OVER, HOUSEHOLD SIZE, AND HOUSEHOLD TYPE: Households with no people 65 years and over (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P19_008N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE 65 YEARS AND OVER, HOUSEHOLD SIZE, AND HOUSEHOLD TYPE: Households with no people 65 years and over; 1-person household (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P19_009N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE 65 YEARS AND OVER, HOUSEHOLD SIZE, AND HOUSEHOLD TYPE: Households with no people 65 years and over; 2-or-more-person household (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P19_010N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE 65 YEARS AND OVER, HOUSEHOLD SIZE, AND HOUSEHOLD TYPE: Households with no people 65 years and over; 2-or-more-person household; Family households (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P19_011N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE 65 YEARS AND OVER, HOUSEHOLD SIZE, AND HOUSEHOLD TYPE: Households with no people 65 years and over; 2-or-more-person household; Nonfamily households (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_001N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Total (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_002N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Married couple household (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_003N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Married couple household; With own children under 18 (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_004N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Married couple household; No own children under 18 (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_005N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Cohabiting couple household (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_006N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Cohabiting couple household; With own children under 18 (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_007N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Cohabiting couple household; No own children under 18 (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_008N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Male householder, no spouse or partner present (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_009N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Male householder, no spouse or partner present; Living alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_010N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Male householder, no spouse or partner present; Living alone; 65 years and over (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_011N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Male householder, no spouse or partner present; With own children under 18 (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_012N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Male householder, no spouse or partner present; With relatives, no own children under 18 (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_013N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Male householder, no spouse or partner present; No relatives present (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_014N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Female householder, no spouse or partner present (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_015N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Female householder, no spouse or partner present; Living alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_016N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Female householder, no spouse or partner present; Living alone; 65 years and over (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_017N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Female householder, no spouse or partner present; With own children under 18 (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_018N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Female householder, no spouse or partner present; With relatives, no own children under 18 (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P20_019N',
        description: 'HOUSEHOLDS BY TYPE AND PRESENCE OF OWN CHILDREN UNDER 18 YEARS: Female householder, no spouse or partner present; No relatives present (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P21_001N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE UNDER 18 YEARS: Total (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P21_002N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE UNDER 18 YEARS: Households with one or more people under 18 (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P21_003N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE UNDER 18 YEARS: Households with one or more people under 18; Family households (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P21_004N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE UNDER 18 YEARS: Households with one or more people under 18; Nonfamily households (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P21_005N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE UNDER 18 YEARS: Households with no people under 18 (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P21_006N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE UNDER 18 YEARS: Households with no people under 18; Family households (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'P21_007N',
        description: 'HOUSEHOLDS BY PRESENCE OF PEOPLE UNDER 18 YEARS: Households with no people under 18; Nonfamily households (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_001N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Total (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_002N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Male householder (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_003N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Male householder; Living alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_004N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Male householder; Living alone; Householder 15 to 64 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_005N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Male householder; Living alone; Householder 65 years and over (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_006N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Male householder; Not living alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_007N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Male householder; Not living alone; Householder 15 to 64 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_008N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Male householder; Not living alone; Householder 65 years and over (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_009N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Female householder (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_010N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Female householder; Living alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_011N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Female householder; Living alone; Householder 15 to 64 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_012N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Female householder; Living alone; Householder 65 years and over (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_013N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Female householder; Not living alone (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_014N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Female householder; Not living alone; Householder 15 to 64 years (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'PCT16_015N',
        description: 'NONFAMILY HOUSEHOLDS BY SEX OF HOUSEHOLDER BY LIVING ALONE BY AGE OF HOUSEHOLDER: Female householder; Not living alone; Householder 65 years and over (NULL for Island Areas)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'GQ_TOTAL',
        description: 'Total group quarters population (P18_001N; P28_001N in Island Areas) (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'GQ_INST',
        description: 'Institutionalized group quarters population (GQ_INST_M + GQ_INST_F) (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'GQ_INST_M',
        description: 'Male institutionalized group quarters population (P18_004N + P18_014N + P18_024N; P28 in Island Areas) (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'GQ_INST_F',
        description: 'Female institutionalized group quarters population (P18_035N + P18_045N + P18_055N; P28 in Island Areas) (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'GQ_NINS',
        description: 'Noninstitutionalized group quarters population (GQ_NINS_M + GQ_NINS_F) (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'GQ_NINS_M',
        description: 'Male noninstitutionalized group quarters population (P18_009N + P18_019N + P18_029N; P28 in Island Areas) (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
      {
        name: 'GQ_NINS_F',
        description: 'Female noninstitutionalized group quarters population (P18_040N + P18_050N + P18_060N; P28 in Island Areas) (NULL for Guam tracts 66010952800 and 66010953500)',
        type: ee_const.var_type.int,
        units: units.count,
      },
    ],
    'gee:visualizations': [
      {
        display_name: 'Total Population (P1_001N)',
        lookat: {
          lat: 41.2,
          lon: -73.3,
          zoom: 8,
        },
        polygon_visualization: {
          property_name: 'P1_001N',
          property_vis: {
            min: [
              0.0,
            ],
            max: [
              8000.0,
            ],
            palette: ['f7fbff', 'c6dbef', '6baed6', '2171b5', '08306b'],
          },
        },
      },
      {
        display_name: 'Total Population (P1_001N)',
        visualize_as: 'FeatureView',
        lookat: {
          lat: 41.2,
          lon: -73.3,
          zoom: 8,
        },
      },
    ],
    'gee:feature_view_ingestion_params': {
      max_features_per_tile: 16000,
      thinning_strategy: 'HIGHER_DENSITY',
      thinning_ranking: ['STATEFP ASC'],
      prerender_tiles: true,
    },
  },
  'sci:citation': |||
    For the creation of any reports, publications, new data sets, derived
    products, or services resulting from the data set, users should
    [cite the US Census Bureau](https://www.census.gov/about/policies/citation.html).
  |||,
  'gee:terms_of_use': |||
    The U.S. Census Bureau offers some of its public data
    in machine-readable format via an Application Programming Interface
    (API). All of the content, documentation, code and related materials
    made available through the API are subject to [these terms and
    conditions](https://www.census.gov/data/developers/about/terms-of-service.html).
  |||,
}

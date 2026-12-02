local id = 'WorldPop/GP/100m/R2025A/v1/age_sex';
local versions = import 'versions.libsonnet';
local version_table = import 'templates/age_sex_versions.libsonnet';

local subdir = 'WorldPop';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';
local version_config = versions(subdir, version_table, id);
local version = version_config.version;

local license = spdx.cc_by_4_0;

local cohorts = [
  {code: '00', desc: 'under 1 year old'},
  {code: '01', desc: 'between 1 and 4 years old'},
  {code: '05', desc: 'between 5 and 9 years old'},
  {code: '10', desc: 'between 10 and 14 years old'},
  {code: '15', desc: 'between 15 and 19 years old'},
  {code: '20', desc: 'between 20 and 24 years old'},
  {code: '25', desc: 'between 25 and 29 years old'},
  {code: '30', desc: 'between 30 and 34 years old'},
  {code: '35', desc: 'between 35 and 39 years old'},
  {code: '40', desc: 'between 40 and 44 years old'},
  {code: '45', desc: 'between 45 and 49 years old'},
  {code: '50', desc: 'between 50 and 54 years old'},
  {code: '55', desc: 'between 55 and 59 years old'},
  {code: '60', desc: 'between 60 and 64 years old'},
  {code: '65', desc: 'between 65 and 69 years old'},
  {code: '70', desc: 'between 70 and 74 years old'},
  {code: '75', desc: 'between 75 and 79 years old'},
  {code: '80', desc: 'between 80 and 84 years old'},
  {code: '85', desc: 'between 85 and 89 years old'},
  {code: '90', desc: '90 years old or above'},
];

local groups = [
  {prefix: 'F', label: 'females'},
  {prefix: 'M', label: 'males'},
  {prefix: 'T', label: 'people'},
];

local cohort_bands = [
  {
    name: g.prefix + '_' + c.code,
    description:
      'Estimated number of ' + g.label + ' ' + c.desc + ' residing in each grid cell',
  }
  for g in groups
  for c in cohorts
];

{
  stac_version: ee_const.stac_version,
  type: ee_const.stac_type.collection,
  stac_extensions: [
    ee_const.ext_eo,
    ee_const.ext_sci,
    ee_const.ext_ver,
  ],
  id: id,
  title: 'WorldPop Global Project Population Data (R2025A): Estimated Age and Sex Structures per 100x100m Grid Square',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    The WorldPop project aims to provide detailed and open-access population
    distribution datasets, built using transparent and peer-reviewed approaches,
    to facilitate the accurate measurement of the impacts of population growth,
    for monitoring changes, and for planning interventions.

    Full details on the methods and datasets used in constructing the
    data, along with open access publications, are provided on the
    [WorldPop website](https://www.worldpop.org/). In brief, recent census-based
    population counts matched to their associated administrative units are
    disaggregated to ~100x100m grid cells through machine learning approaches
    that exploit the relationships between population densities and a range of
    geospatial covariate layers using Random Forest-based dasymetric
    redistribution.

    This dataset depicts the estimated number of people residing in each grid
    cell broken down by age and sex groups for annual epochs from 2015 through
    2030 (Release R2025A, v1). Individual country rasters are constrained to
    settlement areas and adjusted to match national population estimates.
    Countries spanning the antimeridian (`FJI`, `KIR`, `NZL`, `RUS`, `USA`) are
    split at &plusmn;180&deg; longitude into `_EAST` and `_WEST` assets.

    **Upstream missing bands:** Where source GeoTIFFs for specific bands were
    not provided by WorldPop in Release R2025A v1, those bands are completely
    masked (contain no valid pixels) so the 62-band schema remains uniform
    across the collection:

    * `T_F` and `T_M` (total female and total male bands) across all years
      (`2015-2030`): `FJI` (Fiji), `GBR` (United Kingdom), `GRL` (Greenland), and
      `RUS` (Russia)
    * `T_85` (total population aged 85-89): `NRU` (Nauru) in `2025` (`NRU_2025`)
    * `F_10` (female population aged 10-14): `SMR` (San Marino) in `2028`
      (`SMR_2028`)
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + version_config.version_links,
  'gee:categories': ['population'],
  keywords: [
    'demography',
    'population',
    'worldpop',
  ],
  providers: [
    ee.producer_provider('WorldPop', 'https://www.worldpop.org'),
    ee.host_provider(version_config.ee_catalog_url),
  ],
  extent: ee.extent_global('2015-01-01T00:00:00Z', '2031-01-01T00:00:00Z'),
  summaries: {
    'gee:schema': [
      {
        name: 'country',
        description: 'ISO 3166-1 alpha-3 country code (asset IDs include _EAST / _WEST suffixes for antimeridian-spanning countries).',
        type: ee_const.var_type.string,
      },
      {
        name: 'year',
        description: 'Year of the population estimate (2015-2030)',
        type: ee_const.var_type.double,
      },
    ],
    gsd: [
      92.77,
    ],
    'eo:bands': cohort_bands + [
      {
        name: 'T_F',
        description: 'Estimated total number of females residing in each grid cell',
      },
      {
        name: 'T_M',
        description: 'Estimated total number of males residing in each grid cell',
      },
    ],
    'gee:visualizations': [
      {
        display_name: 'Population Aged 25-29',
        lookat: {
          lat: 34.769,
          lon: 113.643,
          zoom: 7,
        },
        image_visualization: {
          band_vis: {
            min: [
              0.0,
            ],
            max: [
              5.0,
            ],
            palette: [
              '24126c',
              '1fff4f',
              'd4ff50',
            ],
            bands: [
              'T_25',
            ],
          },
        },
      },
    ],
  },
  'sci:doi': '10.5258/SOTON/WP00841',
  'sci:citation': |||
    Bondarenko M., Priyatikanto R., Tejedor-Garavito N., Zhang W., McKeen T., Cunningham A.,
    Woods T., Hilton J., Cihan D., Nosatiuk B., Brinkhoff T., Tatem A., Sorichetta A. 2025.
    Estimates of 2015-2030 total number of people per grid square broken down by gender and age
    groupings at a resolution of 3 arc (approximately 100m at the equator) R2025A version v1.
    Global Demographic Data Project - Funded by The Bill and Melinda Gates Foundation (INV-045237).
    WorldPop - School of Geography and Environmental Science, University of Southampton.
    [doi:10.5258/SOTON/WP00841](https://doi.org/10.5258/SOTON/WP00841)
  |||,
  'gee:terms_of_use': |||
    WorldPop datasets are licensed under the Creative Commons Attribution 4.0
    International License. Users are free to use, copy, distribute, transmit,
    and adapt the work for commercial and non-commercial purposes, without
    restriction, as long as clear attribution of the source is provided.
  |||,
}

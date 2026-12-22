local id = 'TIGER/2026/States';
local versions = import 'versions.libsonnet';
local version_table = import 'TIGER_States_versions.libsonnet';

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
  title: 'TIGER: US Census States 2026',
  version: version,
  'gee:type': ee_const.gee_type.table,
  description: |||
    The United States Census Bureau TIGER dataset contains the 2026 boundaries
    for the primary governmental divisions of the United States. In addition
    to the fifty states, the Census Bureau treats the District of Columbia,
    Puerto Rico, and each of the island areas (American Samoa, the Commonwealth
    of the Northern Mariana Islands, Guam, and the U.S. Virgin Islands) as the
    statistical equivalents of States for the purpose of data presentation.
    Each feature represents a state or state equivalent.

    For full technical details on all TIGER 2026 products, see the [TIGER
    technical documentation](https://www2.census.gov/geo/pdfs/maps-data/data/tiger/tgrshp2026/TGRSHP2026_TechDoc.pdf).
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    ee.link.example(id, subdir, basename + '_FeatureView'),
    {
      rel: ee_const.rel.source,
      href: 'https://www2.census.gov/geo/tiger/TIGER2026/STATE/tl_2026_us_state.zip',
    },
  ] + version_config.version_links,
  'gee:categories': ['infrastructure-boundaries'],
  keywords: [
    'census',
    'states',
    'tiger',
    'us',
  ],
  providers: [
    ee.producer_provider('United States Census Bureau', 'https://www.census.gov/programs-surveys/geography/guidance/tiger-data-products-guide.html'),
    ee.host_provider(self_ee_catalog_url),
  ],
  extent: ee.extent(-179.231086, -14.601813, 179.859681, 71.439786,
                    '2026-01-01T00:00:00Z', '2027-01-01T00:00:00Z'),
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
        name: 'DIVISION',
        description: 'Division code',
        type: ee_const.var_type.string,
      },
      {
        name: 'FUNCSTAT',
        description: 'Functional Status',
        type: ee_const.var_type.string,
      },
      {
        name: 'GEOID',
        description: 'State identifier; state FIPS code',
        type: ee_const.var_type.string,
      },
      {
        name: 'GEOIDFQ',
        description: 'Fully qualified Census geographic identifier',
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
        name: 'LSAD',
        description: 'Legal/statistical area description for state',
        type: ee_const.var_type.string,
      },
      {
        name: 'MTFCC',
        description: 'MAF/TIGER feature class code (=G4000)',
        type: ee_const.var_type.string,
      },
      {
        name: 'NAME',
        description: 'State name',
        type: ee_const.var_type.string,
      },
      {
        name: 'REGION',
        description: 'Region code',
        type: ee_const.var_type.string,
      },
      {
        name: 'STATEFP',
        description: 'State FIPS code',
        type: ee_const.var_type.string,
      },
      {
        name: 'STATENS',
        description: 'State GNIS code',
        type: ee_const.var_type.string,
      },
      {
        name: 'STUSPS',
        description: 'US Postal Service state abbreviation',
        type: ee_const.var_type.string,
      },
    ],
    'gee:visualizations': [
      {
        display_name: 'State Boundaries',
        lookat: {
          lat: 37.649,
          lon: -99.844,
          zoom: 5,
        },
        polygon_visualization: {
          property_name: 'ALAND',
          property_vis: {
            min: [
              500000000.0,
            ],
            max: [
              500000000000.0,
            ],
            palette: [
              'purple',
              'blue',
              'green',
              'yellow',
              'orange',
              'red',
            ],
          },
        },
      },
      {
        display_name: 'State Boundaries',
        visualize_as: 'FeatureView',
        lookat: {
          lat: 37.649,
          lon: -99.844,
          zoom: 5,
        },
      },
    ],
    'gee:feature_view_ingestion_params': {
      max_features_per_tile: 250,
      thinning_strategy: 'HIGHER_DENSITY',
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

local id = 'TIGER/2026/TRACT';
local versions = import 'versions.libsonnet';
local version_table = import 'TIGER_TRACT_versions.libsonnet';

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
  title: 'TIGER: US Census Tracts 2026',
  version: version,
  'gee:type': ee_const.gee_type.table,
  description: |||
    This dataset contains the 2026 census
    tracts. Tract areas vary tremendously, but in urban areas are roughly
    equivalent to a neighborhood. There are 85,529 polygon features covering
    the United States, the District of Columbia, Puerto Rico, and the
    Island areas.

    In Connecticut, post-2022 releases replace the 8 legacy counties with 9
    Planning Regions, which affects `COUNTYFP` and `GEOID` joins against
    `TIGER/2020/TRACT` and `TIGER/2026/TABBLOCK20`.

    For full technical details on all TIGER 2026 products, see the
    [TIGER technical documentation](https://www2.census.gov/geo/pdfs/maps-data/data/tiger/tgrshp2026/TGRSHP2026_TechDoc.pdf).
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    ee.link.example(id, subdir, basename + '_FeatureView'),
    {
      rel: ee_const.rel.source,
      href: 'https://www2.census.gov/geo/tiger/TGRGDB26/tlgdb_2026_us_substategeo.gdb.zip',
    },
  ] + version_config.version_links,
  'gee:categories': ['infrastructure-boundaries'],
  keywords: [
    'census',
    'city',
    'neighborhood',
    'tiger',
    'urban',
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
        name: 'MTFCC',
        description: 'MAF/TIGER feature classification code',
        type: ee_const.var_type.string,
      },
      {
        name: 'NAME',
        description: |||
          Census tract name: the census tract code converted to an integer or
          integer plus 2-character decimal if the last two characters are not
          both zeros.
        |||,
        type: ee_const.var_type.string,
      },
      {
        name: 'NAMELSAD',
        description: 'Full name',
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
    ],
    'gee:visualizations': [
      {
        display_name: 'Water Area 2026',
        lookat: {
          lat: 40.74101,
          lon: -73.99172,
          zoom: 11,
        },
        polygon_visualization: {
          property_name: 'AWATER',
          property_vis: {
            min: [
              0.0,
            ],
            max: [
              1e7,
            ],
            palette: ['d8d9d9', 'aaaaaa', 'b6dfe9', '2ea3f2', '0c71c3'],
          },
        },
      },
      {
        display_name: 'Water Area 2026',
        visualize_as: 'FeatureView',
        lookat: {
          lat: 40.74101,
          lon: -73.99172,
          zoom: 11,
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

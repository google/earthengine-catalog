local id = 'TIGER/2026/TABBLOCK20';
local versions = import 'versions.libsonnet';
local version_table = import 'TIGER_Blocks_versions.libsonnet';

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
  title: 'TIGER: US Census Tabulation Blocks 2026',
  version: version,
  'gee:type': ee_const.gee_type.table,
  description: |||
    This dataset contains the 2026 release of
    2020 Census tabulation blocks, roughly equivalent to a city block. There
    are 8,180,866 polygon features covering the United States, the District of
    Columbia, Puerto Rico, and the Island areas.

    Note that this TIGER 2026 release retains the 2020 Census block
    delineation, including Connecticut's 8 legacy counties (whereas
    `TIGER/2026/Counties`, `TIGER/2026/TRACT`, and `TIGER/2026/BG` use
    Planning Regions). Compared to
    `TIGER/2020/TABBLOCK20`, it adds 2020 Decennial Census `POP20` and
    `HOUSING20` counts and `GEOIDFQ20`, and omits `UATYPE20`.

    For full technical details on all TIGER 2026 products, see the
    [TIGER technical documentation](https://www2.census.gov/geo/pdfs/maps-data/data/tiger/tgrshp2026/TGRSHP2026_TechDoc.pdf).
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    ee.link.example(id, subdir, basename + '_FeatureView'),
    {
      rel: ee_const.rel.source,
      href: 'https://www2.census.gov/geo/tiger/TGRGDB26/tlgdb_2026_us_block.gdb.zip',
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
        name: 'ALAND20',
        description: '2020 Census land area',
        type: ee_const.var_type.double,
        units: units.square_m,
      },
      {
        name: 'AWATER20',
        description: '2020 Census water area',
        type: ee_const.var_type.double,
        units: units.square_m,
      },
      {
        name: 'BLOCKCE20',
        description: '2020 Census tabulation block number',
        type: ee_const.var_type.string,
      },
      {
        name: 'COUNTYFP20',
        description: '2020 Census county FIPS code',
        type: ee_const.var_type.string,
      },
      {
        name: 'FUNCSTAT20',
        description: '2020 Census functional status',
        type: ee_const.var_type.string,
      },
      {
        name: 'GEOID20',
        description: |||
          Census block identifier: a concatenation of 2020
          Census state FIPS code, 2020 Census county FIPS
          code, 2020 Census tract code, and 2020 Census
          block number
        |||,
        type: ee_const.var_type.string,
      },
      {
        name: 'GEOIDFQ20',
        description: 'Fully qualified 2020 Census geographic identifier',
        type: ee_const.var_type.string,
      },
      {
        name: 'HOUSING20',
        description: '2020 Census housing unit count',
        type: ee_const.var_type.double,
        units: units.count,
      },
      {
        name: 'INTPTLAT20',
        description: '2020 Census latitude of the internal point',
        type: ee_const.var_type.string,
      },
      {
        name: 'INTPTLON20',
        description: '2020 Census longitude of the internal point',
        type: ee_const.var_type.string,
      },
      {
        name: 'MTFCC20',
        description: 'MAF/TIGER feature class code',
        type: ee_const.var_type.string,
      },
      {
        name: 'NAME20',
        description: |||
          2020 Census tabulation block name: a concatenation
          of Block and the tabulation block number
        |||,
        type: ee_const.var_type.string,
      },
      {
        name: 'POP20',
        description: '2020 Census population count',
        type: ee_const.var_type.double,
        units: units.count,
      },
      {
        name: 'STATEFP20',
        description: '2020 Census state FIPS code',
        type: ee_const.var_type.string,
      },
      {
        name: 'TRACTCE20',
        description: '2020 Census tract code',
        type: ee_const.var_type.string,
      },
      {
        name: 'UACE20',
        description: '2020 Census urban area code',
        type: ee_const.var_type.string,
      },
      {
        name: 'UR20',
        description: '2020 Census urban/rural indicator',
        type: ee_const.var_type.string,
      },
    ],
    'gee:visualizations': [
      {
        display_name: 'Population 2020',
        lookat: {
          lat: 40.74101,
          lon: -73.99172,
          zoom: 13,
        },
        polygon_visualization: {
          property_name: 'POP20',
          property_vis: {
            min: [
              0.0,
            ],
            max: [
              700.0,
            ],
            palette: ['f7f7f7', 'fee08b', 'fc8d59', 'd73027', '7f0000'],
          },
        },
      },
      {
        display_name: 'Population 2020',
        visualize_as: 'FeatureView',
        lookat: {
          lat: 40.74101,
          lon: -73.99172,
          zoom: 13,
        },
      },
    ],
    'gee:feature_view_ingestion_params': {
      max_features_per_tile: 16000,
      thinning_strategy: 'HIGHER_DENSITY',
      thinning_ranking: ['STATEFP20 ASC'],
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

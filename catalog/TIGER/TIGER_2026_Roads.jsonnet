local id = 'TIGER/2026/Roads';
local versions = import 'versions.libsonnet';
local version_table = import 'TIGER_Roads_versions.libsonnet';

local subdir = 'TIGER';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';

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
  title: 'TIGER: US Census Roads 2026',
  version: version,
  'gee:type': ee_const.gee_type.table,
  description: |||
    This United States Census Bureau TIGER dataset contains all road segments
    from the 2026 release, containing over 16.3 million individual line
    features covering the United States, the District of Columbia, Puerto Rico,
    and the Island areas. Each feature represents a road segment geometry
    (a single navigable linear path connected to at least one intersection).

    For full technical details on all TIGER 2026 products, see the [TIGER
    technical documentation](https://www2.census.gov/geo/pdfs/maps-data/data/tiger/tgrshp2026/TGRSHP2026_TechDoc.pdf).
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    ee.link.example(id, subdir, basename + '_FeatureView'),
    {
      rel: ee_const.rel.source,
      href: 'https://www2.census.gov/geo/tiger/TGRGDB26/tlgdb_2026_us_roads.gdb.zip',
    },
  ] + version_config.version_links,
  'gee:categories': ['infrastructure-boundaries'],
  keywords: [
    'census',
    'roads',
    'tiger',
    'us',
  ],
  providers: [
    ee.producer_provider('United States Census Bureau', 'https://www.census.gov/programs-surveys/geography/guidance/tiger-data-products-guide.html'),
    ee.host_provider(self_ee_catalog_url),
  ],
  extent: ee.extent(-177.384348, -14.366538, 179.452980, 71.386170,
                    '2026-01-01T00:00:00Z', '2027-01-01T00:00:00Z'),
  summaries: {
    'gee:schema': [
      {
        name: 'FULLNAME',
        description: 'Concatenation of expanded text for prefix qualifier, prefix direction, prefix type, base name, suffix type, suffix direction, and suffix qualifier',
        type: ee_const.var_type.string,
      },
      {
        name: 'LINEARID',
        description: 'Linear feature identifier used to refer to this segment in other TIGER products',
        type: ee_const.var_type.string,
      },
      {
        name: 'MTFCC',
        description: |||
          MAF/TIGER feature [class code](https://www.census.gov/library/reference/code-lists/mt-feature-class-codes.html),
          identifying primary, secondary, local roads, etc.
        |||,
        type: ee_const.var_type.string,
      },
      {
        name: 'NAME',
        description: 'Base street or road name',
        type: ee_const.var_type.string,
      },
      {
        name: 'PREDIR',
        description: 'Prefix direction code',
        type: ee_const.var_type.string,
      },
      {
        name: 'PREQUAL',
        description: 'Prefix qualifier code',
        type: ee_const.var_type.string,
      },
      {
        name: 'PRETYP',
        description: 'Prefix type code',
        type: ee_const.var_type.string,
      },
      {
        name: 'RTTYP',
        description: 'Route [type code](https://www.census.gov/library/reference/code-lists/route-type-codes.html)',
        type: ee_const.var_type.string,
      },
      {
        name: 'SUFDIR',
        description: 'Suffix direction code',
        type: ee_const.var_type.string,
      },
      {
        name: 'SUFQUAL',
        description: 'Suffix qualifier code',
        type: ee_const.var_type.string,
      },
      {
        name: 'SUFTYP',
        description: 'Suffix type code',
        type: ee_const.var_type.string,
      },
    ],
    'gee:visualizations': [
      {
        display_name: 'Roads',
        lookat: {
          lat: 40.74101,
          lon: -73.99172,
          zoom: 12,
        },
        table_visualization: {
          color: '4285f4',
          width: 1.0,
        },
      },
      {
        display_name: 'Roads',
        visualize_as: 'FeatureView',
        lookat: {
          lat: 40.74101,
          lon: -73.99172,
          zoom: 12,
        },
      },
    ],
    'gee:feature_view_ingestion_params': {
      max_features_per_tile: 16000,
      thinning_strategy: 'GLOBALLY_CONSISTENT',
      thinning_ranking: ['RTTYP ASC'],
      z_order_ranking: ['RTTYP ASC'],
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

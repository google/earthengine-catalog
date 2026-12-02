local id = 'JRC/GWIS/GlobFire/v2/FinalPerimeters';
// TODO(b/224820229): Add these once there is a new version.
// local successor_id = 'JRC/GWIS/GlobFire/v3/FinalPerimeters;
// local latest_id = successor_id;

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';

local license = spdx.cc_by_4_0;
local subdir = 'JRC';

local basename = std.strReplace(id, '/', '_');
local base_filename = basename + '.json';
local catalog_subdir_url = ee_const.catalog_base + subdir + '/';
local self_ee_catalog_url = ee_const.ee_catalog_url + basename;
local parent_url = catalog_subdir_url + 'catalog.json';
local self_url = catalog_subdir_url + base_filename;

{
  stac_version: ee_const.stac_version,
  type: ee_const.stac_type.collection,
  stac_extensions: [
    ee_const.ext_sci,
    ee_const.ext_ver,
  ],
  id: id,
  title: 'GlobFire Final Fire Event Detection Based on MCD64A1',
  version: 'v2',
  'gee:type': ee_const.gee_type.table,
  description: |||
    Fire boundaries based on the MODIS dataset MCD64A1. The data were computed
    based on an algorithm that relies on encoding in a graph structure
    a space-time relationship among patches of burned areas.

    Each fire has a unique number identifying the event.
  |||,
  license: license.id,
  links: [
    ee.link.self_link(self_url),
    ee.link.parent(parent_url),
    ee.link.root(),
    ee.link.example(id, subdir, basename),
    ee.link.preview(subdir, basename),  // Blocks using standardLinks.
    ee.link.license(license.reference),
    ee.link.terms_of_use(self_ee_catalog_url),
    {
      rel: ee_const.rel.source,
      href: 'https://gwis-globfire.s3.amazonaws.com/',
    },
    {
      rel: ee_const.rel.cite_as,
      href: 'https://doi.org/10.1038/s41597-019-0312-2',
    },
    // TODO(b/224820229): Add this when there is a new dataset version.
    // {
    //   rel: ee_const.rel.successor,
    //   href: catalog_subdir_url + std.strReplace(successor_id, '/', '_'),
    //   title: successor_id,
    //   type: ee_const.media_type.stac},
  ],
  'gee:categories': ['fire'],
  keywords: [
    'area',
    'burnt',
    'disaster',
    'fire',
    'globfire',
    'mcd64a1',
    'modis_derived',
    'wildfire',
  ],
  providers: [
    ee.producer_provider('European Commission, Joint Research Centre, Global Wildfire Information System', 'https://doi.org/10.1038/s41597-019-0312-2'),
    ee.host_provider(self_ee_catalog_url),
  ],
  extent: ee.extent_global('2001-01-01T00:00:00Z', '2021-01-01T00:00:00Z'),
  summaries: {
    'gee:schema': [
      {
        name: 'FDate',
        description: 'Final fire date in milliseconds since 1970-01-01',
        type: ee_const.var_type.double,
      },
      {
        name: 'Id',
        description: 'Numeric id of the fire',
        type: ee_const.var_type.int,
      },
      {
        name: 'IDate',
        description: 'Initial fire date in milliseconds since 1970-01-01',
        type: ee_const.var_type.double,
      },
    ],
    'gee:visualizations': [
      {
        display_name: 'GlobFire Final',
        lookat: {
          lat: 38.56,
          lon: -122.121,
          zoom: 12,
        },
        table_visualization: {
          color: 'd63000',
          fill_color: 'ff6e0888',
          width: 1.0,
        },
      },
    ],
    'gee:feature_view_ingestion_params': {
      max_features_per_tile: 1500,
      thinning_strategy: 'HIGHER_DENSITY',
    },
  },
  'sci:doi': '10.1038/s41597-019-0312-2',
  'sci:citation': |||
    Art&eacute;s, T., Oom, D., De Rigo, D., Durrant, T. H., Maianti, P.,
    Libert&agrave;, G., & San-Miguel-Ayanz, J. (2019). A global wildfire dataset
    for the analysis of fire regimes and fire behaviour. Scientific data, 6(1),
    1-11.
    [doi:10.1038/s41597-019-0312-2](https://doi.org/10.1038/s41597-019-0312-2)
  |||,
  'gee:terms_of_use': ee.gee_terms_of_use(license),
  'gee:user_uploaded': true,
  'gee:skip_featureview_generation': true
}

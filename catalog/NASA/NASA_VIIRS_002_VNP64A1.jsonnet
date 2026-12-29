local id = 'NASA/VIIRS/002/VNP64A1';
local subdir = 'NASA';
local versions = import 'versions.libsonnet';
local version_table = import 'templates/VIIRS_VNP64A1_versions.libsonnet';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';
local template = import 'templates/NASA_VIIRS_002_VNP64A1.libsonnet';
local version_config = versions(subdir, version_table, id);
local version = version_config.version;

local license = spdx.proprietary;

local basename = std.strReplace(id, '/', '_');
local base_filename = basename + '.json';
local self_ee_catalog_url = ee_const.ee_catalog_url + basename;

{
  stac_version: ee_const.stac_version,
  type: ee_const.stac_type.collection,
  stac_extensions: [
    ee_const.ext_eo,
    ee_const.ext_sci,
    ee_const.ext_ver,
  ],
  id: id,
  title: 'VNP64A1.002: Burned Area Monthly L4 Global 500m SIN Grid',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    The daily Suomi National Polar-Orbiting Partnership (Suomi NPP) NASA Visible
    Infrared Imaging Radiometer Suite (VIIRS) Burned Area (VNP64A1) Version 2
    data product is a monthly, global gridded 500m product containing per-pixel
    burned area and quality information. The VNP64 burned area mapping approach
    employs 750m VIIRS imagery coupled with 750m VIIRS active fire
    observations.

    VIIRS bands that are both sensitive and insensitive to biomass burning are
    used to detect changes caused by fire and to differentiate them from other
    types of change.

    Documentation:

    * [User's Guide](https://lpdaac.usgs.gov/documents/1330/VNP64A1_User_Guide_V1.pdf)

    * [Algorithm Theoretical Basis Document (ATBD)](https://lpdaac.usgs.gov/documents/572/VNP64A1_ATBD_V1.pdf)

    * [General Documentation](https://doi.org/10.5067/VIIRS/VNP64A1.002)

    * [Land Product Quality Assessment website](https://landweb.modaps.eosdis.nasa.gov/browse?sensor=VIIRS&sat=SNPP)
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    {
      rel: ee_const.rel.cite_as,
      href: 'https://doi.org/10.5067/VIIRS/VNP64A1.002',
    },
  ] + version_config.version_links,
  'gee:categories': ['fire'],
  keywords: [
    'burn',
    'change_detection',
    'land',
    'nasa',
    'surface',
    'viirs',
  ],
  providers: [
    ee.producer_provider('NASA LP DAAC at the USGS EROS Center', 'https://doi.org/10.5067/VIIRS/VNP64A1.002'),
    ee.host_provider(self_ee_catalog_url),
  ],
  'gee:provider_ids': [
    'C2847928673-LPCLOUD',
  ],
  extent: ee.extent_global('2012-01-19T00:00:00Z', null),
  summaries: template.summaries {
    platform: [
      'Suomi NPP',
    ],
    'gee:visualizations': [
      {
        display_name: 'Burn Date',
        lookat: {
          lat: -12.4,
          lon: 130.4,
          zoom: 6,
        },
        image_visualization: {
          band_vis: {
            min: [
              1,
            ],
            max: [
              366,
            ],
            palette: [
             '000080',
             '0000d9',
             '4000ff',
             '8000ff',
             '0080ff',
             '00ffff',
             '00ff80',
             '80ff00',
             'daff00',
             'ffff00',
             'fff500',
             'ffda00',
             'ffb000',
             'ffa400',
             'ff4f00',
             'ff2500',
             'ff0a00',
             'ff00ff',
            ],
            bands: [
              'Burn_Date',
            ],
          },
        },
      },
    ],
  },
  'sci:doi': '10.5067/VIIRS/VNP64A1.002',
  'sci:citation': |||
    Please visit [LP DAAC 'Citing Our Data' page](https://lpdaac.usgs.gov/citing_our_data)
    for information on citing LP DAAC datasets.
  |||,
  'gee:interval': {
    type: 'cadence',
    unit: 'month',
    interval: 1,
  },
  'gee:terms_of_use': |||
    LP DAAC NASA data are freely accessible; however, when an author
    publishes these data or works based on the data, it is requested that the
    author cite the datasets within the text of the publication and include a
    reference to them in the reference list.
  |||,
}

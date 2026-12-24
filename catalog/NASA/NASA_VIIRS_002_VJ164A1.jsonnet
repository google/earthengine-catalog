local id = 'NASA/VIIRS/002/VJ164A1';
local subdir = 'NASA';
local version = '002';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';
local template = import 'templates/NASA_VIIRS_002_VNP64A1.libsonnet';

local license = spdx.proprietary;

local basename = std.strReplace(id, '/', '_');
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
  title: 'VJ164A1.002: Burned Area Monthly L4 Global 500m SIN Grid',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    The Joint Polar Satellite System-1 (JPSS-1) / NOAA-20 NASA Visible
    Infrared Imaging Radiometer Suite (VIIRS) Burned Area (VJ164A1) Version 2
    data product is a monthly, global gridded 500 m product containing
    per-pixel burned area and quality information. The VJ164 burned area
    mapping approach employs 750 m VIIRS imagery coupled with 750 m VIIRS
    active fire observations.

    VIIRS bands that are both sensitive and insensitive to biomass burning are
    used to detect changes caused by fire and to differentiate them from other
    types of change.

    In Earth Engine, fill values (and unburned grid cells in `Burn_Date` and
    `Burn_Date_Uncertainty`) are masked out on ingestion.

    Documentation:

    * [User's Guide](https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-public/documents/VJ164A1_User_Guide_v1.2.pdf)

    * [Algorithm Theoretical Basis Document (ATBD)](https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-public/documents/VNP64A1_ATBD_V1.pdf)

    * [General Documentation](https://doi.org/10.5067/VIIRS/VJ164A1.002)

    * [Land Product Quality Assessment website](https://landweb.modaps.eosdis.nasa.gov/browse?sensor=VIIRS&sat=J1)
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    {
      rel: ee_const.rel.cite_as,
      href: 'https://doi.org/10.5067/VIIRS/VJ164A1.002',
    },
  ],
  'gee:categories': ['fire'],
  keywords: [
    'burn',
    'change_detection',
    'land',
    'monthly',
    'nasa',
    'noaa',
    'surface',
    'viirs',
  ],
  providers: [
    ee.producer_provider(
      'NASA LP DAAC at the USGS EROS Center',
      'https://doi.org/10.5067/VIIRS/VJ164A1.002',
    ),
    ee.host_provider(self_ee_catalog_url),
  ],
  'gee:provider_ids': [
    'C4296434135-LPCLOUD',
  ],
  extent: ee.extent_global('2018-02-01T00:00:00Z', null),
  summaries: template.summaries {
    platform: [
      'NOAA-20',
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
  'sci:doi': '10.5067/VIIRS/VJ164A1.002',
  'sci:citation': |||
    Giglio, L. (2026). VIIRS/JPSS1 Burned Area Monthly Global 500m SIN Grid
    V002 [Data set]. NASA Land Processes Distributed Active Archive Center
    (LP DAAC).
    [doi:10.5067/VIIRS/VJ164A1.002](https://doi.org/10.5067/VIIRS/VJ164A1.002)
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

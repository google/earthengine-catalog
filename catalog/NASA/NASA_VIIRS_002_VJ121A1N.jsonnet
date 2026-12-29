local id = 'NASA/VIIRS/002/VJ121A1N';
local subdir = 'NASA';
local version = '002';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';
local template = import 'templates/NASA_VIIRS_002_VNP21A1.libsonnet';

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
  title: 'VJ121A1N.002: Night Land Surface Temperature and Emissivity Daily 1km',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    The NOAA-20 (JPSS-1) Visible Infrared Imaging Radiometer Suite (VIIRS) Land
    Surface Temperature and Emissivity (LST&E) Night Version 2 product
    (VJ121A1N) is compiled daily from nighttime Level 2 Gridded (L2G)
    intermediate products.

    The L2G process maps the daily VJ121 swath granules onto a sinusoidal MODIS
    grid and stores all observations overlapping a gridded cell for a given
    night. The VJ121A1 algorithm sorts through all these observations for each
    cell and estimates the final LST value as an average from all cloud-free
    observations that have good LST accuracies. Only observations having
    observation coverage more than a certain threshold (15%) are considered for
    this averaging.

    In Earth Engine, scale factors and offsets are already applied and fill
    values are masked out.

    Documentation:

    * [User's Guide](https://lpdaac.usgs.gov/documents/1662/VNP21_User_Guide_V2.pdf)

    * [Algorithm Theoretical Basis Document (ATBD)](https://lpdaac.usgs.gov/documents/1332/VNP21_ATBD_V1.pdf)

    * [General Documentation](https://www.earthdata.nasa.gov/data/catalog/lpcloud-vj121a1n-002)

    * [Land Product Quality Assessment website](https://landweb.modaps.eosdis.nasa.gov/browse?sensor=VIIRS&sat=J1)
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    {
      rel: ee_const.rel.cite_as,
      href: 'https://doi.org/10.5067/VIIRS/VJ121A1N.002',
    },
  ],
  'gee:categories': ['weather-and-climate'],
  keywords: [
    'daily',
    'land',
    'nasa',
    'night',
    'noaa',
    'surface',
    'temperature',
    'viirs',
  ],
  providers: [
    ee.producer_provider(
      'NASA LP DAAC at the USGS EROS Center',
      'https://doi.org/10.5067/VIIRS/VJ121A1N.002'
    ),
    ee.host_provider(self_ee_catalog_url),
  ],
  'gee:provider_ids': [
    'C2545310892-LPCLOUD',
  ],
  extent: ee.extent_global('2018-01-05T00:00:00Z', null),
  summaries: template.summaries {
    'gee:schema': [
      {
        name: 'num_tiles',
        description: |||
          The number of source tiles that were mosaicked to create this image.
        |||,
        type: ee_const.var_type.int,
      },
    ],
    platform: [
      'NOAA-20',
    ],
    'gee:visualizations': [
      {
        display_name: 'Nighttime Land Surface Temperature',
        lookat: {
          lat: 40.0,
          lon: 10.0,
          zoom: 4,
        },
        image_visualization: {
          band_vis: {
            bands: [
              'LST_1KM',
            ],
            min: [
              260.0,
            ],
            max: [
              305.0,
            ],
            palette: [
              '040274',
              '040281',
              '0502a3',
              '0502b8',
              '0502ce',
              '0502e6',
              '0602ff',
              '235cb1',
              '307ef3',
              '269db1',
              '30c8e2',
              '32d3ef',
              '3be285',
              '3ff38f',
              '86e26f',
              '3ae237',
              'b5e22e',
              'd6e21f',
              'fff705',
              'ffd611',
              'ffb613',
              'ff8b13',
              'ff6e08',
              'ff500d',
              'ff0000',
              'de0101',
              'c21301',
              'a71001',
              '911003',
            ],
          },
        },
      },
    ],
  },
  'sci:doi': '10.5067/VIIRS/VJ121A1N.002',
  'sci:citation': |||
    Please visit [LP DAAC 'Citing Our Data' page](https://lpdaac.usgs.gov/citing_our_data)
    for information on citing LP DAAC datasets.
  |||,
  'gee:interval': {
    type: 'cadence',
    unit: 'day',
    interval: 1,
  },
  'gee:terms_of_use': |||
    LP DAAC NASA data are freely accessible; however, when an author
    publishes these data or works based on the data, it is requested that the
    author cite the datasets within the text of the publication and include a
    reference to them in the reference list.
  |||,
}

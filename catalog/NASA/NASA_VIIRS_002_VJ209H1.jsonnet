local id = 'NASA/VIIRS/002/VJ209H1';
local subdir = 'NASA';
local version = 'V002';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';
local template = import 'templates/NASA_VIIRS_002_VNP09H1.libsonnet';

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
  title: 'VJ209H1: VIIRS Surface Reflectance 8-Day L3 Global 500m',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    The 8-day Visible Infrared Imaging Radiometer Suite (VIIRS) Surface
    Reflectance (VJ209H1) Version 2 composite product provides an estimate of
    land surface reflectance from the Joint Polar Satellite System (JPSS-2) /
    NOAA-21 VIIRS sensor for three imagery bands (I1, I2, I3) at nominal
    500 meter resolution (approximately 463 meter). The 500 meter dataset is
    derived through resampling the native 375 meter VIIRS resolution in the L2
    input product. The data are corrected for atmospheric conditions such as the
    effects of molecular gases, including ozone and water vapor, and for the
    effects of atmospheric aerosols. Each pixel represents the best possible
    Level 2G observation during an 8-day period, which is selected on the basis
    of high observation coverage, low sensor angle, the absence of clouds or
    cloud shadow, and aerosol loading. Along with the three reflectance bands,
    this product includes a state quality assurance (QA) layer and a reflectance
    band quality layer.

    The band scale factors are already applied.

    For additional information, visit the VIIRS [Land Product Quality
    Assessment website](https://landweb.modaps.eosdis.nasa.gov/browse?sensor=VIIRS&sat=J2).

    Documentation:

    * [User's Guide](https://lpdaac.usgs.gov/documents/1657/VNP09_User_Guide_V2.pdf)

    * [Algorithm Theoretical Basis Document (ATBD)](https://lpdaac.usgs.gov/documents/122/VNP09_ATBD.pdf)

    * [General Documentation](https://doi.org/10.5067/VIIRS/VJ209H1.002)
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    {
      rel: ee_const.rel.cite_as,
      href: 'https://doi.org/10.5067/VIIRS/VJ209H1.002',
    },
  ],
  'gee:categories': ['satellite-imagery'],
  keywords: [
    '8_day',
    'nasa',
    'noaa',
    'noaa21',
    'reflectance',
    'sr',
    'viirs',
    'vj209h1',
  ],
  providers: [
    ee.producer_provider('NASA LP DAAC at the USGS EROS Center', 'https://doi.org/10.5067/VIIRS/VJ209H1.002'),
    ee.host_provider(self_ee_catalog_url),
  ],
  'gee:provider_ids': [
    'C2817366221-LPCLOUD',
  ],
  extent: ee.extent_global('2023-02-10T00:00:00Z', null),
  summaries: template.summaries {
    platform: [
      'NOAA-21',
    ],
    'gee:visualizations': [
      {
        display_name: 'False Color (I3, I2, I1)',
        lookat: {
          lat: -0.26,
          lon: -162.64,
          zoom: 4,
        },
        image_visualization: {
          band_vis: {
            min: [
              0.0,
            ],
            max: [
              0.3,
            ],
            gamma: [
              1.4,
            ],
            bands: [
              'SurfReflect_I3',
              'SurfReflect_I2',
              'SurfReflect_I1',
            ],
          },
        },
      },
    ],
  },
  'sci:doi': '10.5067/VIIRS/VJ209H1.002',
  'sci:citation': |||
    Vermote, E., Franch, B., Claverie, M. (2023). VIIRS/JPSS2 Surface Reflectance 8-Day L3 Global 500m SIN Grid V002 [Data set]. NASA EOSDIS Land Processes Distributed Active Archive Center. [doi:10.5067/VIIRS/VJ209H1.002](https://doi.org/10.5067/VIIRS/VJ209H1.002)
  |||,
  'gee:interval': {
    type: 'cadence',
    unit: 'day',
    interval: 8,
  },
  'gee:terms_of_use': |||
    LP DAAC NASA data are freely accessible; however, when an author
    publishes these data or works based on the data, it is requested that the
    author cite the datasets within the text of the publication and include a
    reference to them in the reference list.
  |||,
}

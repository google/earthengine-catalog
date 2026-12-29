local id = 'NASA/VIIRS/002/VJ246A2';
local subdir = 'NASA';
local version = '002';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';
local template = import 'templates/NASA_VIIRS_002_VNP46A2.libsonnet';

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
  title:
    'VJ246A2: VIIRS Lunar Gap-Filled BRDF Nighttime Lights Daily L3 ' +
    'Global 500m',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    The NOAA-21 (JPSS-2) Visible Infrared Imaging Radiometer Suite (VIIRS)
    supports a Day-Night Band (DNB) sensor that provides global daily
    measurements of nocturnal visible and near-infrared (NIR) light that are
    suitable for Earth system science and applications. The VIIRS DNB's
    ultra-sensitivity in lowlight conditions generates science-quality nighttime
    products that manifest substantial improvements in sensor resolution and
    calibration when compared to previous eras (such as DMSP/OLS). Such
    improvements allow the VIIRS DNB products to better monitor both the
    magnitude and signature of nighttime phenomena, and anthropogenic sources
    of light emissions.

    VJ246A2 is the short-name for the daily moonlight- and atmosphere-corrected
    Nighttime Lights (NTL) product called VIIRS/NOAA-21 Gap-Filled Lunar
    BRDF-Adjusted Nighttime Lights Daily L3 Global 500m Linear Lat Lon Grid.

    Documentation:

    * [User's Guide](https://landweb.modaps.eosdis.nasa.gov/data/userguide/BlackMarbleUserGuide_Collection2.0_20241203.pdf)

    * [Algorithm Theoretical Basis Document (ATBD)](https://ladsweb.modaps.eosdis.nasa.gov/api/v2/content/archives/Document%20Archive/Science%20Data%20Product%20Documentation/Product%20Generation%20Algorithms/VIIRS_Black_Marble_ATBD_v1.1_July_2020.pdf)

    * [General Documentation](https://ladsweb.modaps.eosdis.nasa.gov/missions-and-measurements/products/VJ246A2/)
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    {
      rel: ee_const.rel.cite_as,
      href: 'https://doi.org/10.5067/VIIRS/VJ246A2.002',
    },
  ],
  'gee:categories': ['population'],
  keywords: [
    'brdf',
    'daily',
    'nasa',
    'nighttime',
    'noaa',
    'noaa21',
    'viirs',
  ],
  providers: [
    ee.producer_provider('NASA LAADS DAAC', 'https://doi.org/10.5067/VIIRS/VJ246A2.002'),
    ee.host_provider(self_ee_catalog_url),
  ],
  'gee:provider_ids': [
    'C4320924614-LAADS',
  ],
  extent: ee.extent_global('2023-02-10T00:00:00Z', null),
  summaries: template.summaries {
    platform: [
      'NOAA-21',
    ],
    'gee:visualizations': [
      {
        display_name: 'Nighttime Lights',
        lookat: {
          lat: 38.0,
          lon: -95.0,
          zoom: 4,
        },
        image_visualization: {
          band_vis: {
            min: [
              0.2,
            ],
            max: [
              4.0,
            ],
            palette: [
              '000839',
              '005082',
              '00a8cc',
              'ffa41b',
              'ffe867',
              'ffffff',
            ],
            bands: [
              'Gap_Filled_DNB_BRDF_Corrected_NTL',
            ],
          },
        },
      },
    ],
  },
  'sci:doi': '10.5067/VIIRS/VJ246A2.002',
  'sci:citation': |||
    Román, M.O., Wang, Z., Sun, Q., Kalb, V., Miller, S.D., Molthan, A.,
    Schultz, L., Bell, J., Stokes, E.C., Pandey, B. and Seto, K.C., et al.
    (2018). NASA's Black Marble nighttime lights product suite.
    Remote Sensing of Environment 210, 113-143.
    [10.1016/j.rse.2018.03.017](https://doi.org/10.1016/j.rse.2018.03.017)
  |||,
  'gee:interval': {
    type: 'cadence',
    unit: 'day',
    interval: 1,
  },
  'gee:terms_of_use': |||
    NASA LAADS DAAC data are freely accessible; however, when an author
    publishes these data or works based on the data, it is requested that the
    author cite the datasets within the text of the publication and include a
    reference to them in the reference list.
  |||,
}

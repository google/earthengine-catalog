local id = 'NASA/VIIRS/002/VNP46A2';
local subdir = 'NASA';
local versions = import 'versions.libsonnet';
local version_table = import 'templates/VIIRS_VNP46A2_versions.libsonnet';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';
local template = import 'templates/NASA_VIIRS_002_VNP46A2.libsonnet';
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
  title:
    'VNP46A2: VIIRS Lunar Gap-Filled BRDF Nighttime Lights Daily L3 ' +
    'Global 500m',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    The Suomi National Polar-orbiting Partnership (SNPP) Visible Infrared
    Imaging Radiometer Suite (VIIRS) supports a Day-Night Band (DNB) sensor that
    provides global daily measurements of nocturnal visible and
    near-infrared(NIR) light that are suitable for Earth system science and
    applications. The VIIRS DNB's ultra-sensitivity in lowlight conditions
    enable us to generate a new set of science-quality nighttime products that
    manifest substantial improvements in sensor resolution and calibration when
    compared to the previous era of Defense Meteorological Satellite
    Program/Operational Linescan System's (DMSP/OLS) nighttime lights image
    products. Such improvements allow the VIIRS DNB products to better monitor
    both the magnitude and signature of nighttime phenomena, and anthropogenic
    sources of light emissions.

    VNP46A2 is the short-name for the daily moonlight- and atmosphere-corrected
    Nighttime Lights (NTL) product called VIIRS/NPP Gap-Filled Lunar
    BRDF-Adjusted Nighttime Lights Daily L3 Global 500m Linear Lat Lon Grid.

    Documentation:

    * [User's Guide](https://ladsweb.modaps.eosdis.nasa.gov/api/v2/content/archives/Document%20Archive/Science%20Data%20Product%20Documentation/VIIRS_Black_Marble_UG_v1.3_Sep_2022.pdf)

    * [Algorithm Theoretical Basis Document (ATBD)](https://ladsweb.modaps.eosdis.nasa.gov/api/v2/content/archives/Document%20Archive/Science%20Data%20Product%20Documentation/Product%20Generation%20Algorithms/VIIRS_Black_Marble_ATBD_v1.1_July_2020.pdf)

    * [General Documentation](https://ladsweb.modaps.eosdis.nasa.gov/missions-and-measurements/products/VNP46A2/)
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    {
      rel: ee_const.rel.cite_as,
      href: 'https://doi.org/10.5067/VIIRS/VNP46A2.002',
    },
  ] + version_config.version_links,
  'gee:categories': ['population'],
  keywords: [
    'brdf',
    'daily',
    // TODO(simonf): Explain why lunar applies to this dataset.
    // 'lunar',
    'nasa',
    'noaa',
    'viirs',
    'nighttime',
  ],
  providers: [
    ee.producer_provider('NASA LAADS DAAC', 'https://doi.org/10.5067/VIIRS/VNP46A2.002'),
    ee.host_provider(self_ee_catalog_url),
  ],
  'gee:provider_ids': [
    'C3365931269-LAADS',
  ],
  extent: ee.extent_global('2012-01-19T00:00:00Z', null),
  summaries: template.summaries {
    platform: [
      'Suomi NPP',
    ],
    'gee:visualizations': [
      {
        display_name: 'brdf',
        lookat: {
          lat: 7.71,
          lon: 17.93,
          zoom: 2,
        },
        image_visualization: {
          band_vis: {
            min: [
              0.0,
            ],
            max: [
              100.0,
            ],
            bands: [
              'DNB_BRDF_Corrected_NTL',
            ],
          },
        },
      },
    ],
  },
  'sci:doi': '10.5067/VIIRS/VNP46A2.002',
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
    LP DAAC NASA data are freely accessible; however, when an author
    publishes these data or works based on the data, it is requested that the
    author cite the datasets within the text of the publication and include a
    reference to them in the reference list.
  |||,
}

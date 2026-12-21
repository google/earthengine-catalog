local id = 'NASA/VIIRS/002/VJ143MA3';
local subdir = 'NASA';
local version = '002';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';
local template = import 'templates/NASA_VIIRS_002_VNP43MA3.libsonnet';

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
  title: 'VJ143MA3: BRDF/Albedo Daily L3 Global 1km SIN Grid',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    The NASA/NOAA Joint Polar Satellite System-1 (JPSS-1, also known as NOAA-20)
    Visible Infrared Imaging Radiometer Suite (VIIRS) Bidirectional Reflectance
    Distribution Function (BRDF) and Albedo (BRDF/Albedo) Version 2 product
    provides albedo estimates at 1000 meter (1 km) resolution. The VJ143MA3
    product is produced daily using 16 days of VIIRS data and is weighted
    temporally to the ninth day. It provides both directional hemispherical
    reflectance (black-sky albedo) at local solar noon and bihemispherical
    reflectance (white-sky albedo) for the nine VIIRS moderate resolution bands
    (M1-M5, M7-M8, M10-M11) and three broadbands (visible, near-infrared (NIR),
    and shortwave). The VJ143 data products are designed to promote the
    continuity of NASA's Moderate Resolution Imaging Spectroradiometer (MODIS)
    BRDF/Albedo data product suite.

    The VJ143 algorithm uses the RossThick/Li-Sparse-Reciprocal (RTLSR)
    semi-empirical kernel-driven BRDF model to reconstruct surface anisotropic
    effects, computing integrated black-sky albedo (BSA) at local solar noon and
    white-sky albedo (WSA) (VJ143MA3). Researchers can use the BRDF model
    parameters with a simple polynomial to obtain black-sky albedo at any solar
    illumination angle. Likewise, both the BSA and WSA Science Dataset (SDS)
    layers can be used with a simple polynomial to manually estimate
    instantaneous actual albedo (blue-sky albedo). Additional details regarding
    the methodology are available in the Algorithm Theoretical Basis Document
    (ATBD).

    In Earth Engine, the 0.001 albedo scale factor is already applied and fill
    values are masked out.

    Documentation:

    * [User's Guide](https://www.umb.edu/spectralmass/viirs-user-guides-c1-and-c2/vnp43ia3-and-vnp43ma3-albedo-products/)

    * [Algorithm Theoretical Basis Document (ATBD)](https://lpdaac.usgs.gov/documents/194/VNP43_ATBD_V1.pdf)

    * [General Documentation](https://doi.org/10.5067/VIIRS/VJ143MA3.002)
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    {
      rel: ee_const.rel.cite_as,
      href: 'https://doi.org/10.5067/VIIRS/VJ143MA3.002',
    },
  ],
  'gee:categories': ['satellite-imagery'],
  keywords: [
    'albedo',
    'brdf',
    'daily',
    'land',
    'nasa',
    'noaa',
    'surface',
    'viirs',
  ],
  providers: [
    ee.producer_provider(
      'NASA LP DAAC at the USGS EROS Center',
      'https://doi.org/10.5067/VIIRS/VJ143MA3.002'
    ),
    ee.host_provider(self_ee_catalog_url),
  ],
  'gee:provider_ids': [
    'C2545310938-LPCLOUD',
  ],
  extent: ee.extent_global('2018-01-01T00:00:00Z', null),
  summaries: template.summaries {
    platform: [
      'NOAA-20',
    ],
    'gee:visualizations': [
      {
        display_name: 'Black-Sky Albedo (Shortwave Broadband)',
        lookat: {
          lat: 38.0,
          lon: -98.0,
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
            palette: [
              '440154',
              '414487',
              '2a788e',
              '22a884',
              '7ad151',
              'fde725',
            ],
            bands: [
              'Albedo_BSA_Shortwave',
            ],
          },
        },
      },
    ],
  },
  'sci:doi': '10.5067/VIIRS/VJ143MA3.002',
  'sci:citation': |||
    Schaaf, C., Z. Wang, A. Erb, I. Paynter. VIIRS/JPSS1 BRDF/Albedo Albedo
    Daily L3 Global 1km SIN Grid V002. 2024, distributed by NASA EOSDIS Land
    Processes Distributed Active Archive Center,
    [10.5067/VIIRS/VJ143MA3.002](https://doi.org/10.5067/VIIRS/VJ143MA3.002).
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

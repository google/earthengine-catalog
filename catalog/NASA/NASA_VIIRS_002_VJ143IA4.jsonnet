local id = 'NASA/VIIRS/002/VJ143IA4';
local subdir = 'NASA';
local version = '002';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';
local template = import 'templates/NASA_VIIRS_002_VNP43IA4.libsonnet';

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
  title: 'VJ143IA4: Nadir BRDF-Adjusted Reflectance Daily L3 Global 500m SIN Grid',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    The NASA/NOAA NOAA-20 (JPSS-1) Visible Infrared Imaging Radiometer Suite
    (VIIRS) Nadir Bidirectional Reflectance Distribution Function (BRDF)
    Adjusted Reflectance (NBAR) Version 2 product provides NBAR estimates at
    500 meter resolution. The VJ143IA4 product is produced daily using 16 days
    of VIIRS data and is weighted temporally to the ninth day. The view angle
    effects are removed from the directional reflectances, resulting in a stable
    and consistent NBAR product. The VJ143 data products are designed to promote
    the continuity of NASA's Moderate Resolution Imaging Spectroradiometer
    (MODIS) BRDF/Albedo data product suite.

    The VJ143 algorithm uses the RossThick/Li-Sparse-Reciprocal (RTLSR)
    semi-empirical kernel-driven BRDF model, with the three kernel weights from
    VJ143IA1 to reconstruct surface anisotropic effects, correcting the
    directional reflectance to a common view geometry (VJ143IA4), while also
    computing integrated black-sky albedo (BSA) at local solar noon and
    white-sky albedo (WSA) (VJ143IA3). Researchers can use the BRDF model
    parameters with a simple polynomial to obtain black-sky albedo at any solar
    illumination angle. Likewise, both the BSA and WSA Science Dataset (SDS)
    layers can be used with a simple polynomial to manually estimate
    instantaneous actual albedo (blue-sky albedo). Additional details regarding
    the methodology are available in the Algorithm Theoretical Basis Document
    (ATBD).

    In Earth Engine, band scale factors are already applied and fill values are
    masked out.

    Documentation:

    * [User's Guide](https://www.umb.edu/spectralmass/viirs-user-guides-c1-and-c2/vnp43ia4-and-vnpma4-nbar-products/)

    * [Algorithm Theoretical Basis Document (ATBD)](https://lpdaac.usgs.gov/documents/194/VNP43_ATBD_V1.pdf)

    * [General Documentation](https://doi.org/10.5067/VIIRS/VJ143IA4.002)
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    {
      rel: ee_const.rel.cite_as,
      href: 'https://doi.org/10.5067/VIIRS/VJ143IA4.002',
    },
  ],
  'gee:categories': ['satellite-imagery'],
  keywords: [
    'brdf',
    'daily',
    'land',
    'nasa',
    'noaa',
    'reflectance',
    'surface',
    'viirs',
  ],
  providers: [
    ee.producer_provider(
      'NASA LP DAAC at the USGS EROS Center',
      'https://doi.org/10.5067/VIIRS/VJ143IA4.002'
    ),
    ee.host_provider(self_ee_catalog_url),
  ],
  'gee:provider_ids': [
    'C2545310926-LPCLOUD',
  ],
  extent: ee.extent_global('2018-01-01T00:00:00Z', null),
  summaries: template.summaries {
    platform: [
      'NOAA-20',
    ],
    'gee:visualizations': [
      {
        display_name: 'Nadir BRDF-Adjusted Reflectance for band I1',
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
              'Nadir_Reflectance_I1',
            ],
          },
        },
      },
    ],
  },
  'sci:doi': '10.5067/VIIRS/VJ143IA4.002',
  'sci:citation': |||
    Schaaf, C., Z. Wang, A. Erb, I. Paynter. VIIRS/JPSS1 BRDF/Albedo Nadir
    BRDF-Adjusted Ref Daily L3 Global 500m SIN Grid V002. 2024, distributed by
    NASA EOSDIS Land Processes Distributed Active Archive Center,
    [10.5067/VIIRS/VJ143IA4.002](https://doi.org/10.5067/VIIRS/VJ143IA4.002).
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

local id = 'NASA/VIIRS/002/VJ114A1';
local subdir = 'NASA';
local version = '002';

local ee_const = import 'earthengine_const.libsonnet';
local ee = import 'earthengine.libsonnet';
local spdx = import 'spdx.libsonnet';
local units = import 'units.libsonnet';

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
  title: 'VJ114A1.002: Thermal Anomalies/Fire Daily L3 Global 1km SIN Grid',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    The daily Joint Polar Satellite System-1 (JPSS-1) / NOAA-20 NASA Visible
    Infrared Imaging Radiometer Suite (VIIRS) Thermal Anomalies and Fire
    (VJ114A1) Version 2 data product provides daily information about active
    fires and other thermal anomalies. The VJ114A1 product is a global, nominal
    1 km (approximately 926.6 m) gridded composite of fire pixels detected from
    VIIRS 750 m bands over a daily (24-hour) period on a Sinusoidal (SIN) grid.
    The VJ114 data products are designed after the Moderate Resolution Imaging
    Spectroradiometer (MODIS) Thermal Anomalies/Fire product suite.

    The `MaxFRP` scale factor (0.1) is already applied, and fill values (`0`
    for `MaxFRP` and `-1` for `sample`) are masked out.

    Known limitations: As a daily Level 3 (L3) composite gridded from 750 m
    observations, small or short-duration fires can be missed, and heavy smoke
    or cloud cover can obscure active fires. For complete information about
    known issues, see the [MODIS/VIIRS Land Quality Assessment known issues
    page](https://landweb.modaps.eosdis.nasa.gov/knownissue?sensor=VIIRS) and
    Section 5.0 of the User's Guide.

    Documentation:

    * [User's Guide](https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-public/documents/VNP14_User_Guide_V1.pdf)

    * [Algorithm Theoretical Basis Document (ATBD)](https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-public/documents/VNP14_ATBD.pdf)

    * [General Documentation](https://doi.org/10.5067/VIIRS/VJ114A1.002)

    * [Land Product Quality Assessment website](https://landweb.modaps.eosdis.nasa.gov/browse?sensor=VIIRS&sat=J1)
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    {
      rel: ee_const.rel.cite_as,
      href: 'https://doi.org/10.5067/VIIRS/VJ114A1.002',
    },
  ],
  'gee:categories': ['fire'],
  keywords: [
    'daily',
    'fire',
    'land',
    'nasa',
    'noaa',
    'surface',
    'viirs',
  ],
  providers: [
    ee.producer_provider(
      'NASA LP DAAC at the USGS EROS Center',
      'https://doi.org/10.5067/VIIRS/VJ114A1.002'
    ),
    ee.host_provider(self_ee_catalog_url),
  ],
  'gee:provider_ids': [
    'C2545310874-LPCLOUD',
  ],
  extent: ee.extent_global('2018-01-05T00:00:00Z', null),
  summaries: {
    gsd: [
      1000.0,
    ],
    'gee:schema': [
      {
        name: 'num_tiles',
        description:
          'The number of source tiles that were mosaicked to create this image.',
        type: ee_const.var_type.int,
      },
    ],
    platform: [
      'NOAA-20',
    ],
    instruments: [
      'VIIRS',
    ],
    'eo:bands': [
      {
        name: 'FireMask',
        description: 'Confidence of fire.',
        'gee:classes': [
          {
            value: 0,
            description: 'Not processed (missing input data)',
          },
          {
            value: 1,
            description: 'Not processed (trim)',
          },
          {
            value: 2,
            description: 'Not processed (obsolete)',
          },
          {
            value: 3,
            description: 'Non-fire water',
          },
          {
            value: 4,
            description: 'Cloud (land or water)',
          },
          {
            value: 5,
            description: 'Non-fire land',
          },
          {
            value: 6,
            description: 'Unknown',
          },
          {
            value: 7,
            description: 'Fire (low confidence)',
          },
          {
            value: 8,
            description: 'Fire (nominal confidence)',
          },
          {
            value: 9,
            description: 'Fire (high confidence)',
          },
        ],
      },
      {
        name: 'MaxFRP',
        description: 'Maximum Fire Radiative Power',
        'gee:units': units.megawatt,
      },
      {
        name: 'QA',
        description:
          'Pixel quality indicators. Bits 3–7 are unused; valid values range ' +
          'from 0 to 6.',
        'gee:bitmask': {
          bitmask_parts: [
            {
              description: 'Land/water state',
              first_bit: 0,
              bit_count: 2,
              values: [
                {
                  value: 0,
                  description: 'Water',
                },
                {
                  value: 1,
                  description: 'Coast',
                },
                {
                  value: 2,
                  description: 'Land',
                },
                {
                  value: 3,
                  description: 'Missing data',
                },
              ],
            },
            {
              description: 'Day/night flag',
              first_bit: 2,
              bit_count: 1,
              values: [
                {
                  value: 0,
                  description: 'Night',
                },
                {
                  value: 1,
                  description: 'Day',
                },
              ],
            },
          ],
          total_bit_count: 3,
        },
      },
      {
        name: 'sample',
        description: 'Sample number within a swath',
      },
    ],
    'gee:visualizations': [
      {
        display_name: 'Maximum Fire Radiative Power',
        lookat: {
          lat: -14.22,
          lon: 38.06,
          zoom: 5,
        },
        image_visualization: {
          band_vis: {
            min: [
              0.0,
            ],
            max: [
              100.0,
            ],
            palette: [
              'ffffb2',
              'fecc5c',
              'fd8d3c',
              'f03b20',
              'bd0026',
            ],
            bands: [
              'MaxFRP',
            ],
          },
        },
      },
    ],
    sample: {
      minimum: 0,
      maximum: 3199,
      'gee:estimated_range': false,
    },
  },
  'sci:doi': '10.5067/VIIRS/VJ114A1.002',
  'sci:citation': |||
    Giglio, L. (2023). VIIRS/JPSS1 Thermal Anomalies and Fire Daily L3 Global
    1km SIN Grid V002 [Data set]. NASA Land Processes Distributed Active Archive
    Center (LP DAAC).
    [doi:10.5067/VIIRS/VJ114A1.002](https://doi.org/10.5067/VIIRS/VJ114A1.002)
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

local id = 'NASA/VIIRS/002/VJ110A1';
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
  title: 'VJ110A1.002: VIIRS/JPSS1 Snow Cover Daily L3 Global 375m SIN Grid',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    The VIIRS/JPSS1 Snow Cover Daily L3 Global 375m SIN Grid (VJ110A1) Version 2
    product provides daily global snow cover extent derived from Visible Infrared
    Imaging Radiometer Suite (VIIRS) observations aboard the Joint Polar
    Satellite System-1 (JPSS-1, also known as NOAA-20) satellite. Daily tiles
    are gridded on a 375 m nominal (~370.65 m) equal-area Sinusoidal projection
    from 6-minute Level-2 swaths (VJ110), selecting the best daytime
    observation per pixel based on solar zenith angle, proximity to nadir, and
    grid-cell coverage.

    Snow cover is identified using the Normalized Difference Snow Index (NDSI),
    calculated from VIIRS 375 m imagery bands I1 (0.640 µm) and I3
    (1.61 µm) over daytime (solar zenith angle < 85°) land and inland
    water pixels, followed by cloud masking (VJ135_L2) and six quality screens
    (inland water, low visible reflectance, low NDSI, combined surface
    temperature/elevation, high shortwave infrared (SWIR) reflectance, and high
    solar zenith angle). Version 2 incorporates MODIS-Aqua cross-calibrated
    radiances, detector quality assurance (QA) scanline averaging, and Snow
    Water Index (SWI) screening (`Basic_QA = 249`).

    In Earth Engine, scale factors are already applied and fill values are
    masked out. Unlike MODIS `MOD10A1`, `VJ110A1` does not include snow albedo
    or `orbit_pnt` bands.

    Documentation:

    * [User's Guide](https://nsidc.org/sites/default/files/documents/user-guide/multi_vnp10a1-v002-userguide.pdf)

    * [Algorithm Theoretical Basis Document (ATBD)](https://nsidc.org/sites/default/files/viirs_snow_cover_atbd_2015.pdf)

    * [General Documentation](https://nsidc.org/data/vj110a1/versions/2)
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    {
      rel: ee_const.rel.cite_as,
      href: 'https://doi.org/10.5067/UAJGR7WVWDDI',
    },
  ],
  'gee:categories': ['cryosphere'],
  keywords: [
    'daily',
    'geophysical',
    'global',
    'nasa',
    'noaa',
    'nsidc',
    'snow',
    'viirs',
  ],
  providers: [
    ee.producer_provider(
      'NASA NSIDC DAAC at CIRES', 'https://doi.org/10.5067/UAJGR7WVWDDI'
    ),
    ee.host_provider(self_ee_catalog_url),
  ],
  'gee:provider_ids': [
    'C3173453979-NSIDC_CPRD',
  ],
  extent: ee.extent_global('2018-01-05T00:00:00Z', null),
  summaries: {
    gsd: [
      375,
    ],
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
    instruments: [
      'VIIRS',
    ],
    'eo:bands': [
      {
        name: 'NDSI_Snow_Cover',
        description: |||
          Scaled NDSI (`NDSI * 100`) computed for VJ110 and selected as the best
          daytime observation of the day. Values 10-100 represent scaled NDSI
          for snow or lake-ice cover (not fractional snow-covered area
          percentage), and 0 indicates snow-free land or reversed snow
          detections.
        |||,
        'gee:units': units.dimensionless,
      },
      {
        name: 'NDSI_Snow_Cover_Class',
        description: |||
          Landcover or flag class describing why NDSI cannot be calculated.
        |||,
        'gee:classes': [
          {
            value: 201,
            description: 'No decision',
          },
          {
            value: 211,
            description: 'Night',
          },
          {
            value: 237,
            description: 'Inland water',
          },
          {
            value: 239,
            description: 'Ocean',
          },
          {
            value: 250,
            description: 'Cloud',
          },
          {
            value: 251,
            description: 'Missing L1B data',
          },
          {
            value: 252,
            description: 'Calibrated L1B data failed',
          },
          {
            value: 253,
            description: 'Bowtie trim',
          },
          {
            value: 254,
            description: 'L1B fill',
          },
        ],
      },
      {
        name: 'NDSI',
        description: |||
          Raw Normalized Difference Snow Index (NDSI) prior to screening or
          cloud masking, computed for all daytime land and inland water pixels.
        |||,
        'gee:units': units.dimensionless,
      },
      {
        name: 'Basic_QA',
        description: |||
          Basic quality estimate of the algorithm result.
        |||,
        'gee:classes': [
          {
            value: 0,
            description: 'Best quality',
          },
          {
            value: 1,
            description: 'Good quality',
          },
          {
            value: 2,
            description: |||
              Poor quality (poor L1B detector QA or reflectance outside
              0.07-1.00)
            |||,
          },
          {
            value: 3,
            description: |||
              Other quality (70 <= solar zenith angle < 85 degrees)
            |||,
          },
          {
            value: 211,
            description: 'Night',
          },
          {
            value: 239,
            description: 'Ocean',
          },
          {
            value: 249,
            description: |||
              Snow Water Index (SWI) screened (SWI <= 0.21; snow cover retained)
            |||,
          },
          {
            value: 250,
            description: 'Cloud',
          },
          {
            value: 251,
            description: 'Missing L1B data',
          },
          {
            value: 252,
            description: 'Calibrated L1B data failed',
          },
          {
            value: 253,
            description: 'Bowtie trim',
          },
          {
            value: 254,
            description: 'L1B fill',
          },
        ],
      },
      {
        name: 'Algorithm_bit_flags_QA',
        description: |||
          Bit flags indicating screen results, cloud confidence flags, and the
          presence of inland water.
        |||,
        'gee:bitmask': {
          bitmask_parts: [
            {
              description: 'Inland water flag',
              bit_count: 1,
              first_bit: 0,
              values: [
                {
                  value: 0,
                  description: 'No',
                },
                {
                  value: 1,
                  description: 'Yes',
                },
              ],
            },
            {
              description: 'Low visible screen',
              bit_count: 1,
              first_bit: 1,
              values: [
                {
                  value: 0,
                  description: 'Passed or not applied',
                },
                {
                  value: 1,
                  description: |||
                    Failed (land I1 or M4 <= 0.07 reversed to 0; inland water
                    <= 0.10 set to 237)
                  |||,
                },
              ],
            },
            {
              description: 'Low NDSI screen',
              bit_count: 1,
              first_bit: 2,
              values: [
                {
                  value: 0,
                  description: 'Passed or not applied',
                },
                {
                  value: 1,
                  description: |||
                    Failed (0.0 < NDSI < 0.10 reversed to 0)
                  |||,
                },
              ],
            },
            {
              description:
                'Combined surface temperature and height screen or flag',
              bit_count: 1,
              first_bit: 3,
              values: [
                {
                  value: 0,
                  description: 'Not triggered',
                },
                {
                  value: 1,
                  description: |||
                    Brightness temperature >= 281 K: reversed to 0 if
                    height < 1300 m, or snow retained and flagged if
                    height >= 1300 m
                  |||,
                },
              ],
            },
            {
              description: 'High SWIR screen or flag',
              bit_count: 1,
              first_bit: 4,
              values: [
                {
                  value: 0,
                  description: 'Not triggered',
                },
                {
                  value: 1,
                  description: |||
                    SWIR (I3) > 0.45 (reversed to 0), or 0.25 < SWIR <= 0.45
                    (snow retained and flagged)
                  |||,
                },
              ],
            },
            {
              description: 'Cloud mask probably cloudy',
              bit_count: 1,
              first_bit: 5,
              values: [
                {
                  value: 0,
                  description: 'No',
                },
                {
                  value: 1,
                  description: 'Yes (treated as clear and flagged)',
                },
              ],
            },
            {
              description: 'Cloud mask probably clear',
              bit_count: 1,
              first_bit: 6,
              values: [
                {
                  value: 0,
                  description: 'No',
                },
                {
                  value: 1,
                  description: 'Yes (treated as clear and flagged)',
                },
              ],
            },
            {
              description: 'Solar zenith flag',
              bit_count: 1,
              first_bit: 7,
              values: [
                {
                  value: 0,
                  description: 'Solar zenith angle < 70 deg or night',
                },
                {
                  value: 1,
                  description: |||
                    70 deg <= solar zenith angle < 85 deg (higher uncertainty)
                  |||,
                },
              ],
            },
          ],
          total_bit_count: 8,
        },
      },
      {
        name: 'granule_pnt',
        description: |||
          Pointer to the L2 swath granule mapped into the tile (index into
          the source HDF5 `GranulePointerArray` metadata, which is not exposed
          in Earth Engine).
        |||,
      },
    ],
    'gee:visualizations': [
      {
        display_name: 'Snow Cover',
        lookat: {
          lat: 30,
          lon: 82,
          zoom: 4,
        },
        image_visualization: {
          band_vis: {
            min: [
              0,
            ],
            max: [
              100,
            ],
            palette: [
              '000000',
              '0dffff',
              '0524ff',
              'ffffff',
            ],
            bands: [
              'NDSI_Snow_Cover',
            ],
          },
        },
      },
    ],
    NDSI_Snow_Cover: {
      minimum: 0,
      maximum: 100,
      'gee:estimated_range': false,
    },
    NDSI: {
      minimum: -1,
      maximum: 1,
      'gee:estimated_range': false,
    },
    granule_pnt: {
      minimum: 0,
      maximum: 254,
      'gee:estimated_range': false,
    },
  },
  'sci:doi': '10.5067/UAJGR7WVWDDI',
  'sci:citation': |||
    Riggs, G. A. and D. K. Hall. (2023). VIIRS/JPSS1 Snow Cover Daily L3 Global
    375m SIN Grid, Version 2 [Data Set]. Boulder, Colorado USA. NASA National
    Snow and Ice Data Center Distributed Active Archive Center.
    [https://doi.org/10.5067/UAJGR7WVWDDI](https://doi.org/10.5067/UAJGR7WVWDDI).
  |||,
  'gee:interval': {
    type: 'cadence',
    unit: 'day',
    interval: 1,
  },
  'gee:terms_of_use': |||
    These data are freely, openly, and fully available to use without
    restrictions, provided that you cite the data according to the recommended
    citation at
    [NSIDC Data Use and Copyright](https://nsidc.org/about/data-use-and-copyright).
    For more information on the NASA EOSDIS Data Use Policy, see
    [NASA Earthdata Data and Information Guidance](https://www.earthdata.nasa.gov/engage/open-data-services-software-policies/data-information-guidance).

    As a condition of using these data, you must cite the use of this data set:

    Riggs, G. A. and D. K. Hall. (2023). VIIRS/JPSS1 Snow Cover Daily L3 Global
    375m SIN Grid, Version 2 [Data Set]. Boulder, Colorado USA. NASA National
    Snow and Ice Data Center Distributed Active Archive Center.
    [https://doi.org/10.5067/UAJGR7WVWDDI](https://doi.org/10.5067/UAJGR7WVWDDI).
  |||,
}

local id = 'NASA/VIIRS/002/VJ115A2H';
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
  title: 'VJ115A2H.002: LAI/FPAR 8-Day L4 Global 500m SIN Grid',
  version: version,
  'gee:type': ee_const.gee_type.image_collection,
  description: |||
    The Joint Polar Satellite System-1 (JPSS-1) / NOAA-20 NASA Visible Infrared
    Imaging Radiometer Suite (VIIRS) Leaf Area Index (LAI) and Fraction of
    Photosynthetically Active Radiation (FPAR) Version 2 data product
    (VJ115A2H) provides an 8-day composite Level 4 (L4) dataset describing the
    vegetative canopy layer at nominal 500 m (approximately 463.3 m) resolution
    on a Sinusoidal (SIN) grid. LAI quantifies the one-sided green leaf area
    per unit ground area in broadleaf canopies and one-half the total needle
    surface area per unit ground area in coniferous canopies. FPAR is the
    fraction of incoming solar radiation at 400 to 700 nm absorbed by the green
    elements of a vegetation canopy. This product is designed after the Terra
    and Aqua Moderate Resolution Imaging Spectroradiometer (MODIS) LAI/FPAR
    operational algorithm to promote continuity of the Earth Observation System
    (EOS) mission.

    The band scale factors (0.01 for `Fpar` and `FparStdDev`; 0.1 for `Lai` and
    `LaiStdDev`) are already applied, and source fill values (249-255 for
    `Fpar` and `Lai`, 248-255 for `FparStdDev` and `LaiStdDev`, and 255 for
    `FparLai_QC` and `FparExtra_QC`) are masked out. In the source HDF-EOS5
    files, raw values 249-254 encode non-vegetated or unclassified land cover
    classes (unclassified, urban/built-up, permanent wetlands, perennial snow
    and ice, barren/sparse vegetation, and water), and 248 indicates that no
    standard deviation is available because the pixel was retrieved with the
    empirical backup algorithm.

    Known limitations:

    * The algorithm runs on all available vegetated pixels without pre-masking
      for clouds, cloud shadows, or aerosols. Users should consult `FparLai_QC`
      (particularly `SCF_QC`, bits 0-2) and `FparExtra_QC` to filter for
      reliable retrievals.
    * Over dense canopies, red and near-infrared (NIR) reflectances can
      saturate, reducing sensitivity to canopy changes and increasing retrieval
      uncertainty (flagged as `SCF_QC = 1`). When the main radiative transfer
      (RT) algorithm fails, an empirical backup algorithm is used and
      `FparStdDev` and `LaiStdDev` are masked.
    * The initial 8-day composite starting 2018-01-01 includes fewer than eight
      daily inputs because NOAA-20 VIIRS observations began on January 5, 2018.
    * For complete information about known issues, see the [MODIS/VIIRS Land
      Quality Assessment website](https://landweb.modaps.eosdis.nasa.gov/knownissue?sensor=VIIRS).

    Documentation:

    * [User's Guide](https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-public/documents/VNP15_User_Guide.pdf)

    * [Algorithm Theoretical Basis Document (ATBD)](https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-public/documents/VNP15_ATBD.pdf)

    * [General Documentation](https://doi.org/10.5067/VIIRS/VJ115A2H.002)

    * [Land Product Quality Assessment website](https://landweb.modaps.eosdis.nasa.gov/browse?sensor=VIIRS&sat=J1)
  |||,
  license: license.id,
  links: ee.standardLinks(subdir, id) + [
    {
      rel: ee_const.rel.cite_as,
      href: 'https://doi.org/10.5067/VIIRS/VJ115A2H.002',
    },
  ],
  'gee:categories': ['vegetation-indices'],
  keywords: [
    '8_day',
    'fpar',
    'lai',
    'land',
    'nasa',
    'noaa',
    'surface',
    'viirs',
  ],
  providers: [
    ee.producer_provider(
      'NASA LP DAAC at the USGS EROS Center',
      'https://doi.org/10.5067/VIIRS/VJ115A2H.002'
    ),
    ee.host_provider(self_ee_catalog_url),
  ],
  'gee:provider_ids': [
    'C2545310879-LPCLOUD',
  ],
  extent: ee.extent_global('2018-01-01T00:00:00Z', null),
  summaries: {
    gsd: [
      500.0,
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
        name: 'Fpar',
        description: 'Fraction of Photosynthetically Active Radiation.',
        'gee:units': units.unspecified_fraction,
      },
      {
        name: 'FparExtra_QC',
        description:
          'Pass-through Quality Control (QC) for FPAR and LAI. Bit 7 is unused.',
        'gee:bitmask': {
          bitmask_parts: [
            {
              description: 'Cloud detection and confidence',
              first_bit: 0,
              bit_count: 2,
              values: [
                {
                  value: 0,
                  description: 'Confident clear',
                },
                {
                  value: 1,
                  description: 'Probably clear',
                },
                {
                  value: 2,
                  description: 'Probably cloudy',
                },
                {
                  value: 3,
                  description: 'Confident cloudy',
                },
              ],
            },
            {
              description: 'Cloud shadow',
              first_bit: 2,
              bit_count: 1,
              values: [
                {
                  value: 0,
                  description: 'No cloud shadow',
                },
                {
                  value: 1,
                  description: 'Shadow',
                },
              ],
            },
            {
              description: 'Thin cirrus',
              first_bit: 3,
              bit_count: 1,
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
              description: 'Aerosol quantity',
              first_bit: 4,
              bit_count: 2,
              values: [
                {
                  value: 0,
                  description: 'Climatology',
                },
                {
                  value: 1,
                  description: 'Low',
                },
                {
                  value: 2,
                  description: 'Average',
                },
                {
                  value: 3,
                  description: 'High',
                },
              ],
            },
            {
              description: 'Snow/Ice',
              first_bit: 6,
              bit_count: 1,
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
          ],
          total_bit_count: 7,
        },
      },
      {
        name: 'FparLai_QC',
        description: 'Quality for LAI and FPAR',
        'gee:bitmask': {
          bitmask_parts: [
            {
              description: 'SCF_QC',
              first_bit: 0,
              bit_count: 3,
              values: [
                {
                  value: 0,
                  description: |||
                    Main (RT) method used, best result possible (no saturation)
                  |||,
                },
                {
                  value: 1,
                  description: |||
                    Main (RT) method used with saturation. Good, very usable.
                  |||,
                },
                {
                  value: 2,
                  description: |||
                    Main (RT) method failed due to bad geometry, empirical
                    algorithm used
                  |||,
                },
                {
                  value: 3,
                  description: |||
                    Main (RT) method failed due to problems other than geometry,
                    empirical algorithm used
                  |||,
                },
                {
                  value: 4,
                  description: |||
                    Pixel not produced at all, value couldn't be retrieved (for
                    example, bad Level 1B (L1B) data, unusable surface
                    reflectance input, or water pixel)
                  |||,
                },
              ],
            },
            {
              description: 'DeadDetector',
              first_bit: 3,
              bit_count: 1,
              values: [
                {
                  value: 0,
                  description: 'Both red and NIR detectors are fine',
                },
                {
                  value: 1,
                  description: 'At least one band has dead detector',
                },
              ],
            },
            {
              description: 'BiomeType',
              first_bit: 4,
              bit_count: 4,
              values: [
                {
                  value: 0,
                  description: 'Water',
                },
                {
                  value: 1,
                  description: 'Grasses/cereal crops',
                },
                {
                  value: 2,
                  description: 'Shrubs',
                },
                {
                  value: 3,
                  description: 'Broadleaf crops',
                },
                {
                  value: 4,
                  description: 'Savanna',
                },
                {
                  value: 5,
                  description: 'Evergreen broadleaf forest',
                },
                {
                  value: 6,
                  description: 'Deciduous broadleaf forest',
                },
                {
                  value: 7,
                  description: 'Evergreen needleleaf forest',
                },
                {
                  value: 8,
                  description: 'Deciduous needleleaf forest',
                },
                {
                  value: 9,
                  description: 'Non-vegetated',
                },
                {
                  value: 10,
                  description: 'Urban',
                },
                {
                  value: 11,
                  description: 'Unclassified',
                },
                {
                  value: 12,
                  description: 'Filled Value',
                },
              ],
            },
          ],
          total_bit_count: 8,
        },
      },
      {
        name: 'FparStdDev',
        description: 'Standard deviation of FPAR',
        'gee:units': units.unspecified_fraction,
      },
      {
        name: 'Lai',
        description: 'Leaf Area Index',
        'gee:units': units.area_fraction,
      },
      {
        name: 'LaiStdDev',
        description: 'Standard deviation for LAI',
        'gee:units': units.area_fraction,
      },
    ],
    'gee:visualizations': [
      {
        display_name: 'Leaf Area Index (LAI)',
        lookat: {
          lat: 59.09,
          lon: 7.35,
          zoom: 4,
        },
        image_visualization: {
          band_vis: {
            min: [
              0.0,
            ],
            max: [
              5.0,
            ],
            palette: [
              'a50026',
              'd73027',
              'f46d43',
              'fdae61',
              'fee08b',
              'ffffbf',
              'd9ef8b',
              'a6d96a',
              '66bd63',
              '1a9850',
              '006837',
            ],
            bands: [
              'Lai',
            ],
          },
        },
      },
    ],
    Fpar: {
      minimum: 0.0,
      maximum: 1.0,
      'gee:estimated_range': false,
    },
    FparStdDev: {
      minimum: 0.0,
      maximum: 1.0,
      'gee:estimated_range': false,
    },
    Lai: {
      minimum: 0.0,
      maximum: 10.0,
      'gee:estimated_range': false,
    },
    LaiStdDev: {
      minimum: 0.0,
      maximum: 10.0,
      'gee:estimated_range': false,
    },
  },
  'sci:doi': '10.5067/VIIRS/VJ115A2H.002',
  'sci:citation': |||
    Myneni, R. (2023). VIIRS/JPSS1 Leaf Area Index/FPAR 8-Day L4 Global 500m
    SIN Grid V002 [Data set]. NASA Land Processes Distributed Active Archive
    Center (LP DAAC).
    [doi:10.5067/VIIRS/VJ115A2H.002](https://doi.org/10.5067/VIIRS/VJ115A2H.002)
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

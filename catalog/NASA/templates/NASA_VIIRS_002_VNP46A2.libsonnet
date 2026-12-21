local ee_const = import 'earthengine_const.libsonnet';
local units = import 'units.libsonnet';

{
  summaries: {
    gsd: [
      500.0,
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
    instruments: [
      'VIIRS',
    ],
    'eo:bands': [
      {
        name: 'DNB_BRDF_Corrected_NTL',
        description: 'BRDF-corrected DNB NTL radiance',
        'gee:units': units.radiance_nanowatts_cm2,
      },
      {
        name: 'DNB_Lunar_Irradiance',
        description: |||
          DNB lunar irradiance in nWatts/cm^2 (0.1 scale factor is already
          applied).
        |||,
      },
      {
        name: 'Gap_Filled_DNB_BRDF_Corrected_NTL',
        description: 'Gap-filled BRDF-corrected DNB NTL radiance',
        'gee:units': units.radiance_nanowatts_cm2,
      },
      {
        name: 'Latest_High_Quality_Retrieval',
        description: |||
          Number of days since the latest high-quality BRDF-corrected DNB
          radiance retrieval.
        |||,
        'gee:units': units.day,
      },
      {
        name: 'Mandatory_Quality_Flag',
        description: 'Mandatory quality flag of BRDF-corrected DNB radiance',
        'gee:classes': [
          {
            value: 0,
            description: 'High-Quality, Main Algorithm',
          },
          {
            value: 1,
            description: |||
              Poor-Quality, Main Algorithm (Outlier, potential cloud
              contamination, or other issues)
            |||,
          },
          {
            value: 2,
            description: |||
              Poor-Quality, Main Algorithm (High solar zenith angle 102-108°)
            |||,
          },
          {
            value: 3,
            description: 'Poor-Quality, Main Algorithm (Lunar eclipse)',
          },
          {
            value: 4,
            description: 'Poor-Quality, Main Algorithm (Aurora)',
          },
          {
            value: 5,
            description: 'Poor-Quality, Main Algorithm (Glint)',
          },
        ],
      },
      {
        name: 'QF_Cloud_Mask',
        description: 'Quality flag for cloud mask',
        'gee:bitmask': {
          bitmask_parts: [
            {
              description: 'Day/Night',
              bit_count: 1,
              values: [
                {
                  description: 'Night',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'Day',
                },
              ],
              first_bit: 0,
            },
            {
              description: 'Land/Water Background',
              first_bit: 1,
              bit_count: 3,
              values: [
                {
                  value: 0,
                  description: 'Land & Desert',
                },
                {
                  value: 1,
                  description: 'Land no Desert',
                },
                {
                  value: 2,
                  description: 'Inland Water',
                },
                {
                  value: 3,
                  description: 'Sea Water',
                },
                {
                  value: 5,
                  description: 'Coastal',
                },
              ],
            },
            {
              description: 'Cloud Mask Quality',
              first_bit: 4,
              bit_count: 2,
              values: [
                {
                  description: 'Poor',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'Low',
                },
                {
                  value: 2,
                  description: 'Medium',
                },
                {
                  value: 3,
                  description: 'High',
                },
              ],
            },
            {
              description: 'Cloud Detection Results & Confidence Indicator',
              first_bit: 6,
              bit_count: 2,
              values: [
                {
                  description: 'Confident Clear',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'Probably Clear',
                },
                {
                  value: 2,
                  description: 'Probably Cloudy',
                },
                {
                  value: 3,
                  description: 'Confident Cloudy',
                },
              ],
            },
            {
              description: 'Shadow Detected',
              first_bit: 8,
              bit_count: 1,
              values: [
                {
                  description: 'No',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'Yes',
                },
              ],
            },
            {
              description: 'Cirrus Detection (IR) (BTM15 - BTM16)',
              first_bit: 9,
              bit_count: 1,
              values: [
                {
                  description: 'No cloud',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'Cloud',
                },
              ],
            },
            {
              description: 'Snow/Ice Surface',
              first_bit: 10,
              bit_count: 1,
              values: [
                {
                  description: 'No Snow/Ice',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'Snow/Ice',
                },
              ],
            },
            {
              description: 'VI used',
              first_bit: 11,
              bit_count: 1,
              values: [
                {
                  description: 'No',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'Yes',
                },
              ],
            },
            {
              description: 'Aurora detected',
              first_bit: 12,
              bit_count: 1,
              values: [
                {
                  description: 'No',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'Yes',
                },
              ],
            },
            {
              description: 'Lunar eclipse detected',
              first_bit: 13,
              bit_count: 1,
              values: [
                {
                  description: 'No',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'Yes',
                },
              ],
            },
          ],
          total_bit_count: 14,
        },
      },
      {
        name: 'Snow_Flag',
        description: 'Flag for snow cover',
        'gee:classes': [
          {
            value: 0,
            description: 'No Snow/Ice',
          },
          {
            value: 1,
            description: 'Snow/Ice',
          },
        ],
      },
    ],
    DNB_Lunar_Irradiance: {
      minimum: 0.0,
      maximum: 6553.4,
      'gee:estimated_range': false,
    },
    Latest_High_Quality_Retrieval: {
      minimum: 0,
      maximum: 254,
      'gee:estimated_range': false,
    },
    Mandatory_Quality_Flag: {
      minimum: 0,
      maximum: 5,
      'gee:estimated_range': false,
    },
    QF_Cloud_Mask: {
      minimum: 0,
      maximum: 65534,
      'gee:estimated_range': false,
    },
    Snow_Flag: {
      minimum: 0,
      maximum: 1,
      'gee:estimated_range': false,
    },
  },
}

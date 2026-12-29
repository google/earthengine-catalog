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
        name: 'Burn_Date',
        description: 'Ordinal day of burn (1-366) for each 500 m grid cell.',
      },
      {
        name: 'Burn_Date_Uncertainty',
        description: |||
          Estimated uncertainty in date of burn, in days. Unburned, unmapped,
          and water grid cells are masked out.
        |||,
        'gee:units': units.day,
      },
      {
        name: 'QA',
        description: 'Quality Assurance Indicators',
        'gee:bitmask': {
          bitmask_parts: [
            {
              description: 'land/water state',
              bit_count: 1,
              values: [
                {
                  description: 'water grid cell',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'land grid cell',
                },
              ],
              first_bit: 0,
            },
            {
              description: |||
                Valid data flag (0 = false, 1 = true). A value of 1 indicates
                that there was sufficient valid data in the reflectance time
                series for the grid cell to be processed.
              |||,
              bit_count: 1,
              values: [
                {
                  description: 'false',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'true',
                },
              ],
              first_bit: 1,
            },
            {
              description: |||
                Shortened mapping period (0 = false, 1 = true). This flag
                indicates that the period of reliable mapping does not encompass
                the full one-month product period.
              |||,
              bit_count: 1,
              values: [
                {
                  description: 'false',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'true',
                },
              ],
              first_bit: 2,
            },
            {
              description: |||
                Grid cell was relabeled during the contextual relabeling phase
                of the algorithm (0 = false, 1 = true).
              |||,
              bit_count: 1,
              values: [
                {
                  description: 'false',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'true',
                },
              ],
              first_bit: 3,
            },
            {
              description: 'Spare bit set to 0',
              bit_count: 1,
              values: [
                {
                  description: 'Spare bit',
                  value: 0,
                },
              ],
              first_bit: 4,
            },
            {
              description: |||
                Special condition code reserved for unburned grid cells. This
                code provides an explanation for any grid cells that were
                summarily classified as unburned by the detection algorithm due
                to special circumstances.
              |||,
              bit_count: 3,
              values: [
                {
                  description: 'burned, unmapped, or water grid cells',
                  value: 0,
                },
                {
                  value: 1,
                  description: 'Valid observations spaced too sparsely in time',
                },
                {
                  value: 2,
                  description: |||
                    Too few training observations or insufficient spectral
                    separability between burned and unburned classes.
                  |||,
                },
                {
                  value: 3,
                  description: 'Apparent burn date at limits of time series',
                },
                {
                  value: 4,
                  description: 'Apparent water contamination',
                },
                {
                  value: 5,
                  description: 'Persistent hot spot',
                },
                {
                  value: 6,
                  description: 'Reserved for future use',
                },
                {
                  value: 7,
                  description: 'Reserved for future use',
                },
              ],
              first_bit: 5,
            },
          ],
          total_bit_count: 8,
        },
      },
      {
        name: 'First_Day',
        description: 'First day of the year of reliable change detection.',
      },
      {
        name: 'Last_Day',
        description: 'Last day of the year of reliable change detection.',
      },
    ],
    Burn_Date: {
      minimum: 1,
      maximum: 366,
      'gee:estimated_range': false,
    },
    First_Day: {
      minimum: 1,
      maximum: 366,
      'gee:estimated_range': false,
    },
    Last_Day: {
      minimum: 1,
      maximum: 366,
      'gee:estimated_range': false,
    },
  },
}

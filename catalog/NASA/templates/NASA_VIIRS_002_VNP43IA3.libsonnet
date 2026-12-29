local ee_const = import 'earthengine_const.libsonnet';

local bands = [
  {
    id: 'I1',
    center_wavelength: 0.64,
    wavelength: '0.600 - 0.680µm',
  },
  {
    id: 'I2',
    center_wavelength: 0.865,
    wavelength: '0.850 - 0.880µm',
  },
  {
    id: 'I3',
    center_wavelength: 1.61,
    wavelength: '1.580 - 1.640µm',
  },
];

local albedo_range = {
  minimum: 0.0,
  maximum: 1.0,
  'gee:estimated_range': false,
};

local quality_range = {
  minimum: 0,
  maximum: 1,
  'gee:estimated_range': false,
};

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
        name: 'Albedo_BSA_' + band.id,
        description:
          'Black-sky albedo at local solar noon for band ' + band.id +
          ' (0.001 scale factor already applied).',
        center_wavelength: band.center_wavelength,
        'gee:wavelength': band.wavelength,
      }
      for band in bands
    ] + [
      {
        name: 'Albedo_WSA_' + band.id,
        description:
          'White-sky albedo for band ' + band.id +
          ' (0.001 scale factor already applied).',
        center_wavelength: band.center_wavelength,
        'gee:wavelength': band.wavelength,
      }
      for band in bands
    ] + [
      {
        name: 'BRDF_Albedo_Band_Mandatory_Quality_' + band.id,
        description: 'BRDF/Albedo mandatory quality for band ' + band.id,
        'gee:classes': [
          {
            value: 0,
            description: 'Processed, good quality (full BRDF inversions)',
          },
          {
            value: 1,
            description:
              'Processed, see other QA (magnitude BRDF inversions)',
          },
        ],
      }
      for band in bands
    ],
    'gee:visualizations': [
      {
        display_name: 'Black-sky albedo for band I1',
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
              'Albedo_BSA_I1',
            ],
          },
        },
      },
    ],
    Albedo_BSA_I1: albedo_range,
    Albedo_BSA_I2: albedo_range,
    Albedo_BSA_I3: albedo_range,
    Albedo_WSA_I1: albedo_range,
    Albedo_WSA_I2: albedo_range,
    Albedo_WSA_I3: albedo_range,
    BRDF_Albedo_Band_Mandatory_Quality_I1: quality_range,
    BRDF_Albedo_Band_Mandatory_Quality_I2: quality_range,
    BRDF_Albedo_Band_Mandatory_Quality_I3: quality_range,
  },
}

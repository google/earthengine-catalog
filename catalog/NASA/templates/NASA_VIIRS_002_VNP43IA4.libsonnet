local ee_const = import 'earthengine_const.libsonnet';

local imagery_bands = [
  {
    name: 'I1',
    center_wavelength: 0.64,
    wavelength: '0.600 - 0.680 µm',
  },
  {
    name: 'I2',
    center_wavelength: 0.865,
    wavelength: '0.850 - 0.880 µm',
  },
  {
    name: 'I3',
    center_wavelength: 1.61,
    wavelength: '1.580 - 1.640 µm',
  },
];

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
        name: 'BRDF_Albedo_Band_Mandatory_Quality_' + band.name,
        description: 'BRDF/Albedo mandatory quality for band ' + band.name,
        'gee:classes': [
          {
            value: 0,
            description: 'Processed, good quality (full BRDF inversions)',
          },
          {
            value: 1,
            description: 'Processed, see other QA (magnitude BRDF inversions)',
          },
        ],
      }
      for band in imagery_bands
    ] + [
      {
        name: 'Nadir_Reflectance_' + band.name,
        description:
          'Nadir BRDF-Adjusted Reflectance at local solar noon for band ' +
          band.name + ' (0.0001 scale factor is already applied).',
        center_wavelength: band.center_wavelength,
        'gee:wavelength': band.wavelength,
      }
      for band in imagery_bands
    ],
  },
}

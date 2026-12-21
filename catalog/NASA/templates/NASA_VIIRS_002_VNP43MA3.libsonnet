local ee_const = import 'earthengine_const.libsonnet';

local albedo_bands = [
  { id: 'M1', desc: 'band M1' },
  { id: 'M2', desc: 'band M2' },
  { id: 'M3', desc: 'band M3' },
  { id: 'M4', desc: 'band M4' },
  { id: 'M5', desc: 'band M5' },
  { id: 'M7', desc: 'band M7' },
  { id: 'M8', desc: 'band M8' },
  { id: 'M10', desc: 'band M10' },
  { id: 'M11', desc: 'band M11' },
  { id: 'Vis', desc: 'the visible broadband' },
  { id: 'NIR', desc: 'the near-infrared (NIR) broadband' },
  { id: 'Shortwave', desc: 'the shortwave broadband' },
];

{
  summaries: {
    gsd: [
      1000.0,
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
        name: 'Albedo_BSA_' + b.id,
        description:
          'Black-sky albedo at local solar noon for ' + b.desc +
          ' (0.001 scale factor is already applied).',
      }
      for b in albedo_bands
    ] + [
      {
        name: 'Albedo_WSA_' + b.id,
        description:
          'White-sky albedo at local solar noon for ' + b.desc +
          ' (0.001 scale factor is already applied).',
      }
      for b in albedo_bands
    ] + [
      {
        name: 'BRDF_Albedo_Band_Mandatory_Quality_' + b.id,
        description: 'BRDF/Albedo mandatory quality for ' + b.desc + '.',
        'gee:classes': [
          {
            value: 0,
            description: 'Full BRDF inversions',
          },
          {
            value: 1,
            description: 'Magnitude BRDF inversions',
          },
        ],
      }
      for b in albedo_bands
    ],
  },
}

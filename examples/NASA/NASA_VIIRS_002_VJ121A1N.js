var dataset = ee.ImageCollection('NASA/VIIRS/002/VJ121A1N')
                  .filter(ee.Filter.date('2024-04-01', '2024-05-01'));

var visualization = {
  bands: ['LST_1KM'],
  min: 260.0,
  max: 305.0,
  palette: [
    '040274', '040281', '0502a3', '0502b8', '0502ce', '0502e6',
    '0602ff', '235cb1', '307ef3', '269db1', '30c8e2', '32d3ef',
    '3be285', '3ff38f', '86e26f', '3ae237', 'b5e22e', 'd6e21f',
    'fff705', 'ffd611', 'ffb613', 'ff8b13', 'ff6e08', 'ff500d',
    'ff0000', 'de0101', 'c21301', 'a71001', '911003',
  ],
};

Map.setCenter(10.0, 40.0, 4);
Map.addLayer(
    dataset.median(), visualization, 'Nighttime Land Surface Temperature');

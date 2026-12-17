var dataset = ee.ImageCollection('NASA/VIIRS/002/VJ115A2H')
                  .filter(ee.Filter.date('2026-07-01', '2026-08-01'));

var visualization = {
  bands: ['Lai'],
  min: 0.0,
  max: 5.0,
  palette: [
    'a50026', 'd73027', 'f46d43', 'fdae61', 'fee08b', 'ffffbf',
    'd9ef8b', 'a6d96a', '66bd63', '1a9850', '006837',
  ],
};

Map.setCenter(7.35, 59.09, 4);
Map.addLayer(dataset, visualization, 'Leaf Area Index (LAI)');

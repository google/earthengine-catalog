var dataset = ee.FeatureCollection('TIGER/2026/TABBLOCK20');

var visParams = {
  min: 0.0,
  max: 700.0,
  palette: ['f7f7f7', 'fee08b', 'fc8d59', 'd73027', '7f0000']
};

var image = ee.Image().float().paint(dataset, 'POP20');

Map.setCenter(-73.99172, 40.74101, 13);
Map.addLayer(ee.Image(1), {min: 0, max: 1}, 'background');
Map.addLayer(image, visParams, 'TIGER/2026/TABBLOCK20');
Map.addLayer(dataset, null, 'for Inspector', false);

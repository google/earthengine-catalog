var dataset = ee.FeatureCollection('TIGER/2026/TRACT');

var visParams = {
  min: 0.0,
  max: 1e7,
  palette: ['d8d9d9', 'aaaaaa', 'b6dfe9', '2ea3f2', '0c71c3']
};

var image = ee.Image().float().paint(dataset, 'AWATER');
var tractOutlines = dataset.style({
  color: '888888',
  fillColor: '00000000',
  width: 0.5
});

Map.setCenter(-73.99172, 40.74101, 9);
Map.addLayer(ee.Image(1), {min: 0, max: 1}, 'background');
Map.addLayer(image, visParams, 'TIGER/2026/TRACT');
Map.addLayer(tractOutlines, {}, 'Tract outlines');
Map.addLayer(dataset, null, 'for Inspector', false);

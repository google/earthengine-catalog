var dataset = ee.FeatureCollection('TIGER/2026/Counties');
var visParams = {
  palette: ['purple', 'blue', 'green', 'yellow', 'orange', 'red'],
  min: 500000000.0,
  max: 5000000000.0,
  opacity: 0.8,
};
var image = ee.Image().float().paint(dataset, 'ALAND');
var countyOutlines = dataset.style({
  color: 'black',
  fillColor: '00000000',
  width: 1
});
Map.setCenter(-99.844, 37.649, 7);
Map.addLayer(image, visParams, 'TIGER/2026/Counties');
Map.addLayer(countyOutlines, {}, 'County outlines');
Map.addLayer(dataset, null, 'for Inspector', false);

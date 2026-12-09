var dataset = ee.FeatureCollection('TIGER/2026/ZCTA5');
var visParams = {
  palette: ['purple', 'blue', 'green', 'yellow', 'orange', 'red'],
  min: 500000,
  max: 500000000,
};
var image = ee.Image().float().paint(dataset, 'ALAND20');
var zctaOutlines = dataset.style({
  color: 'black',
  fillColor: '00000000',
  width: 1
});
Map.setCenter(-93.8008, 40.7177, 9);
Map.addLayer(image, visParams, 'TIGER/2026/ZCTA5');
Map.addLayer(zctaOutlines, {}, 'borders', false);
Map.addLayer(dataset, {}, 'for Inspector', false);

var dataset = ee.FeatureCollection('TIGER/2020/Tracts_DHC');

var visParams = {
  min: 0,
  max: 8000,
  palette: ['f7fbff', 'c6dbef', '6baed6', '2171b5', '08306b']
};

var image = ee.Image().float().paint(dataset, 'P1_001N');
var outlines = dataset.style({
  color: '888888',
  fillColor: '00000000',
  width: 0.5
});

Map.setCenter(-73.3, 41.2, 8);
Map.addLayer(ee.Image(1), {palette: ['f5f5f5']}, 'background');
Map.addLayer(image, visParams, 'TIGER/2020/Tracts_DHC');
Map.addLayer(outlines, {}, 'Tract outlines', false);
Map.addLayer(dataset, null, 'for Inspector', false);

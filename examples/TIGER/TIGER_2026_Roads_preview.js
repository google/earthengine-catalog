var dataset = ee.FeatureCollection('TIGER/2026/Roads');

var lon = -73.99172;
var lat = 40.74101;

var background = ee.Image.constant(1).visualize({palette: ['f5f5f5']});

var visualized = ee.Image().paint(dataset, 0, 1).visualize({palette: ['4285f4']});
var imageWithBackground = background.blend(visualized);

var pixels = 256;
var lat_delta = 0.06;
var lon_delta = 0.08;

var areaOfInterest = ee.Geometry.Rectangle(
    [lon - lon_delta, lat - lat_delta, lon + lon_delta, lat + lat_delta], null, false);

var imageParams = {
  dimensions: [pixels, pixels],
  region: areaOfInterest,
  crs: 'EPSG:4326',
  format: 'png',
};

print(ui.Thumbnail({image: imageWithBackground, params: imageParams}));

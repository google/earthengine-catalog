var dataset = ee.FeatureCollection('TIGER/2026/TABBLOCK20');

var lon = -73.99172;
var lat = 40.74101;

var background = ee.Image.constant(1).visualize({palette: ['f5f5f5']});

var image = ee.Image().float().paint(dataset, 'POP20');

var visParams = {
  palette: ['f7f7f7', 'fee08b', 'fc8d59', 'd73027', '7f0000'],
  min: 0.0,
  max: 700.0,
};

var visualized = image.visualize(visParams);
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

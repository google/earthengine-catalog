var dataset = ee.FeatureCollection('TIGER/2026/TRACT');

var lon = -73.99172;
var lat = 40.74101;

var background = ee.Image.constant(1).visualize({palette: ['f5f5f5']});

var image = ee.Image().float().paint(dataset, 'AWATER');
var tractOutlines = dataset.style({
  color: '888888',
  fillColor: '00000000',
  width: 0.5
});

var visParams = {
  palette: ['d8d9d9', 'aaaaaa', 'b6dfe9', '2ea3f2', '0c71c3'],
  min: 0.0,
  max: 1e7,
};

var visualized = image.visualize(visParams).blend(tractOutlines);
var imageWithBackground = background.blend(visualized);

var pixels = 256;
var lat_delta = 0.2;
var lon_delta = 0.25;

var areaOfInterest = ee.Geometry.Rectangle(
    [lon - lon_delta, lat - lat_delta, lon + lon_delta, lat + lat_delta], null, false);

var imageParams = {
  dimensions: [pixels, pixels],
  region: areaOfInterest,
  crs: 'EPSG:4326',
  format: 'png',
};

print(ui.Thumbnail({image: imageWithBackground, params: imageParams}));

var dataset = ee.FeatureCollection('TIGER/2020/Tracts_DHC');
var roi = ee.Geometry.Rectangle([-74.5, 40.3, -72.0, 42.1], null, false);
var region = dataset.filterBounds(roi);

var visParams = {
  min: 0,
  max: 8000,
  palette: ['f7fbff', 'c6dbef', '6baed6', '2171b5', '08306b']
};

var background = ee.Image.constant(1).visualize({palette: ['f5f5f5']});
var pop = ee.Image().float().paint(region, 'P1_001N').visualize(visParams);

var image = background.blend(pop);

var pixels = 256;
var imageParams = {
  dimensions: [pixels, pixels],
  region: roi,
  crs: 'EPSG:4326',
  format: 'png',
};

print(ui.Thumbnail({image: image, params: imageParams}));

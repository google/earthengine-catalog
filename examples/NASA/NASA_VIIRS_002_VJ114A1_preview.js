var dataset = ee.ImageCollection('NASA/VIIRS/002/VJ114A1')
                  .filter(ee.Filter.date('2026-08-01', '2026-11-01'));

var lon = 38.06;
var lat = -14.22;
var delta = 12.0;

var phi = lat * (Math.PI / 180);
var delta2 = delta / Math.cos(phi);

var areaOfInterest = ee.Geometry.Rectangle(
    [lon - delta2, lat - delta, lon + delta2, lat + delta], null, false);

var maxFrpVis = {
  min: 0.0,
  max: 100.0,
  palette: ['ffffb2', 'fecc5c', 'fd8d3c', 'f03b20', 'bd0026'],
};
var visualizedImage = dataset.select('MaxFRP').max().visualize(maxFrpVis);

// Overlay on top of a dark ETOPO1 water/land background.
var waterLand = ee.Image('NOAA/NGDC/ETOPO1').select('bedrock').gt(0.0);
var backgroundPalette = ['0b1d26', '222222'];
var waterLandBackground = waterLand.visualize({palette: backgroundPalette});

var imageWithBackground = waterLandBackground.blend(visualizedImage);

var pixels = 256;
var imageParams = {
  dimensions: [pixels, pixels],
  region: areaOfInterest,
  crs: 'EPSG:3857',
  format: 'png',
};

print(ui.Thumbnail({image: imageWithBackground, params: imageParams}));

Map.setCenter(lon, lat, 5);
Map.addLayer(imageWithBackground, {}, 'Preview');

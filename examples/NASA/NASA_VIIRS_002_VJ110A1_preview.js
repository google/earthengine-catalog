var dataset = ee.ImageCollection('NASA/VIIRS/002/VJ110A1')
                  .filter(ee.Filter.date('2025-04-01', '2025-05-01'));
var snowCover = dataset.select('NDSI_Snow_Cover').mean();
var snowCoverVis = {
  min: 0.0,
  max: 100.0,
  palette: ['000000', '0dffff', '0524ff', 'ffffff'],
};

var lon = 82;
var lat = 30;
var delta = 10;

var phi = lat * (Math.PI / 180);
var delta2 = delta / Math.cos(phi);

var areaOfInterest = ee.Geometry.Rectangle(
    [lon - delta2, lat - delta, lon + delta2, lat + delta], null, false);

var visualizedImage = snowCover.visualize(snowCoverVis);

// Overlay on top of ETOPO1 bedrock background.
var waterLand = ee.Image('NOAA/NGDC/ETOPO1').select('bedrock').gt(0.0);
var backgroundPalette = ['cadetblue', 'gray'];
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

Map.setCenter(lon, lat, 4);
Map.addLayer(imageWithBackground, {}, 'Preview');

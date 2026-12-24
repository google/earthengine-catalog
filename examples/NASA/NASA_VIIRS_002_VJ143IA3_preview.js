var dataset = ee.ImageCollection('NASA/VIIRS/002/VJ143IA3')
                  .filter(ee.Filter.date('2024-06-01', '2024-06-10'));

var blackSkyAlbedo = dataset.select('Albedo_BSA_I1').mean();

var visParams = {
  min: 0.0,
  max: 0.3,
  palette: [
    '440154',
    '414487',
    '2a788e',
    '22a884',
    '7ad151',
    'fde725',
  ],
};

var lon = -98.0;
var lat = 38.0;
var delta = 20;

var phi = lat * (Math.PI / 180);
var delta2 = delta / Math.cos(phi);

var areaOfInterest = ee.Geometry.Rectangle(
    [lon - delta2, lat - delta, lon + delta2, lat + delta], null, false);

var visualizedImage = blackSkyAlbedo.visualize(visParams);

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

Map.setCenter(lon, lat, 4);
Map.addLayer(imageWithBackground, {}, 'Black-sky albedo for band I1');

print(ui.Thumbnail({image: imageWithBackground, params: imageParams}));

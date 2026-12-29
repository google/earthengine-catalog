var dataset = ee.ImageCollection('NASA/VIIRS/002/VJ121A1N')
                  .filter(ee.Filter.date('2024-04-01', '2024-05-01'));

var visualization = {
  bands: ['LST_1KM'],
  min: 260.0,
  max: 305.0,
  palette: [
    '040274', '040281', '0502a3', '0502b8', '0502ce', '0502e6',
    '0602ff', '235cb1', '307ef3', '269db1', '30c8e2', '32d3ef',
    '3be285', '3ff38f', '86e26f', '3ae237', 'b5e22e', 'd6e21f',
    'fff705', 'ffd611', 'ffb613', 'ff8b13', 'ff6e08', 'ff500d',
    'ff0000', 'de0101', 'c21301', 'a71001', '911003',
  ],
};

var lon = 10.0;
var lat = 40.0;
var pixels = 256;
Map.setCenter(lon, lat, 4);
Map.setOptions('SATELLITE');

// Degrees in EPSG:4326.
var delta = 20.0;

var image = dataset.select(['LST_1KM']).median();
Map.addLayer(image, visualization, 'Nighttime Land Surface Temperature');

var rgb = image.visualize(visualization);

var areaOfInterest = ee.Geometry.Rectangle(
    [lon - delta, lat - delta, lon + delta, lat + delta], null, false);

// Create a gray background image for ocean and no-data pixels.
var backgroundImage = ee.Image.constant(1).visualize({palette: ['#808080']});

// Combine images.
var combinedImage = backgroundImage.blend(rgb);

var visParams = {
  dimensions: [pixels, pixels],
  region: areaOfInterest,
  crs: 'EPSG:4326',
  format: 'png',
};

print(ui.Thumbnail({image: combinedImage, params: visParams}));

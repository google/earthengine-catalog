var visParams = {
  min: 0.0,
  max: 0.5,
  bands: ['soilMoisture'],
  palette: [
    'ffffd9', 'edf8b1', 'c7e9b4', '7fcdbb', '41b6c4',
    '1d91c0', '225ea8', '253494', '081d58'
  ]
};

// thumbnail location
var lon = -119.3777;
var lat = 47.4417;

// Water/land background
var background = ee.Image('NOAA/NGDC/ETOPO1').select('bedrock').gt(0.0)
    .visualize({palette: ['cadetblue', 'lightgray']});

var delta = 1.0;
var pixels = 256;

var collection = ee.ImageCollection('NASA/NISAR/L3_SME2')
    .filterDate('2026-07-01', '2026-07-02');
var image = collection.select('soilMoisture').mosaic().visualize(visParams);
var imageWithBackground = ee.ImageCollection([background, image]).mosaic();

var areaOfInterest = ee.Geometry.Rectangle(
    [lon - delta, lat - delta, lon + delta, lat + delta], null, false);

// Specify the thumbnail parameters.
var imageParams = {
  dimensions: [pixels, pixels],
  region: areaOfInterest,
  crs: 'EPSG:3857',
  format: 'png',
};

print(ui.Thumbnail({image: imageWithBackground, params: imageParams}));
Map.setCenter(lon, lat, 9);
Map.addLayer(imageWithBackground, {}, 'NISAR Soil Moisture V1');

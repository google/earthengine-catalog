var dataset = ee.ImageCollection('NASA/VIIRS/002/VJ115A2H')
                  .filter(ee.Filter.date('2026-07-01', '2026-08-01'));

var visualization = {
  bands: ['Lai'],
  min: 0.0,
  max: 5.0,
  palette: [
    'a50026', 'd73027', 'f46d43', 'fdae61', 'fee08b', 'ffffbf',
    'd9ef8b', 'a6d96a', '66bd63', '1a9850', '006837',
  ],
};

var lon = 7.35;
var lat = 59.09;

Map.setCenter(lon, lat, 4);
Map.setOptions('SATELLITE');

var delta = 10.0;
var phi = lat * (Math.PI / 180);
var delta2 = delta / Math.cos(phi);
// Width and height of the thumbnail image.
var pixels = 256;

var waterLand = ee.Image('NOAA/NGDC/ETOPO1').select('bedrock').gt(0.0);
var waterLandBackground =
    waterLand.visualize({palette: ['cadetblue', 'lightgray']});

var laiImage = dataset.select(['Lai']).mosaic().visualize(visualization);
var imageWithBg = waterLandBackground.blend(laiImage);

var areaOfInterest = ee.Geometry.Rectangle(
    [lon - delta2, lat - delta, lon + delta2, lat + delta], null, false);

var visParams = {
  dimensions: [pixels, pixels],
  region: areaOfInterest,
  crs: 'EPSG:3857',
  format: 'png',
};

Map.addLayer(imageWithBg, {}, 'Leaf Area Index (LAI)');

print(ui.Thumbnail({image: imageWithBg, params: visParams}));

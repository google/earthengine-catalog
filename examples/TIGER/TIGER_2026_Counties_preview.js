var dataset = ee.FeatureCollection('TIGER/2026/Counties');

var lon = -99.844;
var lat = 37.649;

var waterLand = ee.Image('NOAA/NGDC/ETOPO1').select('bedrock').gt(0.0);
var background = waterLand.visualize({palette: ['cadetblue', 'lightgray']});

var image = ee.Image().float().paint(dataset, 'ALAND');
var countyOutlines = dataset.style({
  color: 'black',
  fillColor: '00000000',
  width: 1
});

var visParams = {
  palette: ['purple', 'blue', 'green', 'yellow', 'orange', 'red'],
  min: 500000000.0,
  max: 5000000000.0,
};

var visualized = image.visualize(visParams).blend(countyOutlines);
var imageWithBackground = background.blend(visualized);

var pixels = 256;
var lat_delta = 10;
var lon_delta = 15;

var areaOfInterest = ee.Geometry.Rectangle(
    [lon - lon_delta, lat - lat_delta, lon + lon_delta, lat + lat_delta], null, false);

var imageParams = {
  dimensions: [pixels, pixels],
  region: areaOfInterest,
  crs: 'EPSG:4326',
  format: 'png',
};

print(ui.Thumbnail({image: imageWithBackground, params: imageParams}));

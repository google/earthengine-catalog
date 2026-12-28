var dataset = ee.FeatureCollection('FEMA/NRI/CENSUS_TRACTS/V1_20');

var lon = -77.5;
var lat = 36.5;
var delta = 4.0;

var phi = lat * (Math.PI / 180);
var delta2 = delta / Math.cos(phi);

var areaOfInterest = ee.Geometry.Rectangle(
    [lon - delta2, lat - delta, lon + delta2, lat + delta], null, false);

var visParams = {
  min: 0.0,
  max: 100.0,
  palette: ['4d6dbd', '509bc7', 'f0d55d', 'e07069', 'c7445d'],
};

var tracts = dataset.filterBounds(areaOfInterest);
var riskVis =
    ee.Image().float().paint(tracts, 'RISK_SCORE').visualize(visParams);

var waterLand = ee.Image('NOAA/NGDC/ETOPO1').select('bedrock').gt(0.0);
var waterLandBackground =
    waterLand.visualize({palette: ['cadetblue', 'lightgray']});

var imageWithBg = waterLandBackground.blend(riskVis);

var pixels = 256;
var imageParams = {
  dimensions: [pixels, pixels],
  region: areaOfInterest,
  crs: 'EPSG:3857',
  format: 'png',
};

Map.setCenter(lon, lat, 6);
Map.addLayer(imageWithBg, {}, 'Composite National Risk Index Score Preview');

print(ui.Thumbnail({image: imageWithBg, params: imageParams}));

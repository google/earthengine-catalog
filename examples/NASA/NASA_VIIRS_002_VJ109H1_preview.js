var dataset = ee.ImageCollection('NASA/VIIRS/002/VJ109H1')
                  .filter(ee.Filter.date('2026-09-30', '2026-10-08'));

var lon = -120.5;
var lat = 37.5;
var delta = 3.5;

var phi = lat * (Math.PI / 180);
var delta2 = delta / Math.cos(phi);

var areaOfInterest = ee.Geometry.Rectangle(
    [lon - delta2, lat - delta, lon + delta2, lat + delta], null, false);

var falseColorVis = {
  min: 0.0,
  max: 0.3,
  gamma: 1.4,
};
var visualizedImage =
    dataset.select(['SurfReflect_I3', 'SurfReflect_I2', 'SurfReflect_I1'])
        .mosaic()
        .visualize(falseColorVis);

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

Map.setCenter(lon, lat, 6);
Map.addLayer(imageWithBackground, {}, 'Preview');

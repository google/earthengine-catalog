var qualityMask = function(image) {
  return image.updateMask(image.select('QA').eq(1));
};

var dataset = ee.ImageCollection('LARSE/GEDI/GEDI04_D_002').map(qualityMask);

var visualization = {
  bands: ['agbd'],
  min: 1.0,
  max: 60.0,
  palette: [
    'darkred',
    'red',
    'orange',
    'green',
    'darkgreen',
  ]
};

Map.setCenter(-60.0, -5.0, 6);
Map.addLayer(dataset, visualization, 'Aboveground Biomass Density');

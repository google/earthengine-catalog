var dataset = ee.ImageCollection('NASA/VIIRS/002/VJ114A1')
                  .filter(ee.Filter.date('2026-08-01', '2026-11-01'));

var maxFrp = dataset.select('MaxFRP').max();
var maxFrpVis = {
  min: 0.0,
  max: 100.0,
  palette: ['ffffb2', 'fecc5c', 'fd8d3c', 'f03b20', 'bd0026'],
};
Map.setCenter(38.06, -14.22, 5);
Map.addLayer(maxFrp, maxFrpVis, 'Maximum Fire Radiative Power');

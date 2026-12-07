var dataset = ee.ImageCollection('WorldPop/GP/100m/R2025A/v1/age_sex')
    .filter(ee.Filter.eq('year', 2025));

var visualization = {
  bands: ['T_25'],
  min: 0.0,
  max: 5.0,
  palette: ['24126c', '1fff4f', 'd4ff50']
};

Map.setCenter(113.643, 34.769, 7);

Map.addLayer(dataset, visualization, 'Population Aged 25-29');

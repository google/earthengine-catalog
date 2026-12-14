var fvLayer = ui.Map.FeatureViewLayer('TIGER/2026/TRACT_FeatureView');

var visParams = {
  opacity: 1,
  color: {
    property: 'AWATER',
    mode: 'linear',
    palette: ['d8d9d9', 'aaaaaa', 'b6dfe9', '2ea3f2', '0c71c3'],
    min: 0,
    max: 1e7
  }
};

fvLayer.setVisParams(visParams);
fvLayer.setName('Water area by US census tract');

Map.setCenter(-73.99172, 40.74101, 11);
Map.add(fvLayer);

var fvLayer = ui.Map.FeatureViewLayer('TIGER/2026/TABBLOCK20_FeatureView');

var visParams = {
  opacity: 1,
  color: {
    property: 'POP20',
    mode: 'linear',
    palette: ['f7f7f7', 'fee08b', 'fc8d59', 'd73027', '7f0000'],
    min: 0,
    max: 700
  }
};

fvLayer.setVisParams(visParams);
fvLayer.setName('Population by US census block');

Map.setCenter(-73.99172, 40.74101, 13);
Map.add(fvLayer);

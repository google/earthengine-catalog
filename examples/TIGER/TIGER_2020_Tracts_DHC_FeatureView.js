var fvLayer = ui.Map.FeatureViewLayer('TIGER/2020/Tracts_DHC_FeatureView');

var visParams = {
  opacity: 1,
  polygonStrokeColor: '888888',
  polygonFillColor: {
    property: 'P1_001N',
    mode: 'linear',
    palette: ['f7fbff', 'c6dbef', '6baed6', '2171b5', '08306b'],
    min: 0,
    max: 8000
  }
};

fvLayer.setVisParams(visParams);
fvLayer.setName('2020 total population by US census tract');

Map.setCenter(-73.3, 41.2, 8);
Map.add(fvLayer);

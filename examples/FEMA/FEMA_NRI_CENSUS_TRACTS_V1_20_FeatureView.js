var fvLayer = ui.Map.FeatureViewLayer(
    'FEMA/NRI/CENSUS_TRACTS/V1_20_FeatureView');

var visParams = {
  opacity: 0.85,
  color: {
    property: 'RISK_SCORE',
    mode: 'linear',
    palette: ['4d6dbd', '509bc7', 'f0d55d', 'e07069', 'c7445d'],
    min: 0,
    max: 100,
  },
};

fvLayer.setVisParams(visParams);
fvLayer.setName('Composite National Risk Index Score (RISK_SCORE)');

Map.setCenter(-77.5, 36.5, 6);
Map.add(fvLayer);

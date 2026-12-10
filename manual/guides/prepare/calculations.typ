#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Calculations on layers])
#show: usecase.with(
  related: (
    "mosaic",
  ),
)

The purpose of this vignette is to show how to train and cross-validate `SDeMo` models.

Layers can be manipulated as any other objects on which you can perform arithmetic. In other words, you can substract, add, multiply, and divide layers, either with other layers or with numbers. We will illustrate this by creating a resistance map for a functional connectivity analysis #cite(<land21omnis>), based on landcover information #cite(<tuan14globa>) over the island of Corsica. This dataset is coming from the #link("https://geobon.org/")[GEO BON] STAC catalogue.

```julia
using STAC
biab = STAC.Catalog("https://stac.geobon.org/");
aoi = getpolygon(PolygonData(OpenStreetMap, Places); place="Corsica")
```

= Arithmetic on layers

To create a resistance map, we need to decide on a score for the resistance of each class of land use. For the sake of an hypothetical example, we will assume that the species we care about can easily traverse forested habitats, is less fond of shrubs, fields, etc., and is a poor swimmer who is afraid of cities. Think of it as your typical forestry graduate student.

```julia
resistance = [0.1, 0.1, 0.1, 0.2, 0.4, 0.5, 0.7, 0.9, 1.2, 0.8, 1.2, 0.95]
resistance = resistance ./ sum(resistance)
```

We retrieve the layers:

```julia
n_layers = length(biab["earthenv_landcover"].items)
landuse = SDMLayer{Float32}[
  SDMLayer(biab["earthenv_landcover"].items["class_$(i)"].assets["class_$(i)"]; SDT.boundingbox(aoi)...)
  for i in 1:n_layers
]
mask!(landuse, aoi)
```

We can multiply a layer by some quantity:

```julia
2landuse[1]
```

or add a quantity to the layer:

```julia
landuse[1] + 2
```

This speeds up the calculation of our final resistance map considerably:

```julia
resistance_layer = mosaic(sum, resistance .* landuse)
resistance_layer /= maximum(resistance_layer)
```

= Statistics on layers

Layers can be used in conjunction with functions for statistics:

```julia
using Statistics
using StatsBase
```

For example, the median resistance value in our map is

```julia
median(resistance_layer)
```

We can also grab the quantiles:

```julia
quantile(resistance_layer, [0.05, 0.95])
```

Because layers can be combined, it is easy to calculate the $z$-score for the resistance layer as

```julia
(resistance_layer - mean(resistance_layer))/std(resistance_layer)
```
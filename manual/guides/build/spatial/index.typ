#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Models from spatial data])
#show: usecase.with(
  related: (
    "SDM",
    "labels",
    "features"
  ),
)

In this vignette, we will look at the different ways to declare a model based on spatial data. This is likely the most common way of declaring a model.

A model from spatial data requires three pieces of information: a series of layers with predictors, a layer with cells associated to presences, and a layer with cells associated to absences.

The initial step is to download the layers to the correct extent, using the following flowchart:

```d2
#| echo: false
direction: right

vars: {
  d2-config: {
    layout-engine: tala
  }
}

aoi -> layer -> mask
poly -> aoi: "Use directly"
occ -> aoi: "Use boundingbox"
aoi: "Area of interest"
layer: "Download layers"
mask: "Mask the layers"
poly: "Polygon"
occ: "Occurrences"
```

```julia
aoi = getpolygon(PolygonData(NaturalEarth, Countries); resolution = 10)["Switzerland"]
L = Vector{SDMLayer{Float32}}(RasterData(CHELSA2, BioClim), aoi)
mask!(L, aoi)
```

The next step is to collect some occurrences:

```julia
records = Occurrences(mask(GBIF.download("10.15468/dl.wye52h"), aoi))
length(records)
```

We can now turn this information into a layer of presences:

```julia
presencelayer = mask(first(L), records)
```

This layer is now used to generate the pseudo-absences:

```julia
background = sqrt.(pseudoabsencemask(DistanceToEvent, presencelayer))
absencelayer = backgroundpoints(
    nodata(background, x -> !(sqrt(4.0) <= x <= sqrt(30.0))),
    2sum(presencelayer),
)
```

The model can now be declared with the usual syntax:

```julia
model = SDM(RawData, DecisionTree, L, presencelayer, absencelayer)
```

We can check that this model is geo-referenced:

```julia
isgeoreferenced(model)
```

And train it:

```julia
train!(model)
```

All models, whether trained on spatial data or not, can make spatial predictions, when the input given is a vector of layers. The prediction is returned as a layer:

```julia
predict(model, L; threshold=false)
```
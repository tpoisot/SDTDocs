#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Models from spatial data])
#show: usecase.with(
  related: (
    "SDM",
    "labels",
    "instances"
  ),
)

In this vignette, we will look at the different ways to declare a model based on spatial data. This is likely the most common way of declaring a model.

A model from spatial data requires three pieces of information: a series of layers with predictors, a layer with cells associated to presences, and a layer with cells associated to absences.

The initial step is to download the layers to the correct extent, using the following flowchart:

```d2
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
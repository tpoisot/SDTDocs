#import "@preview/calepin:0.1.0" as calepin
#import "/.pages/usecase.typ": usecase

#show: usecase.with(
  name: [Getting started],
  id: <getting-started>,
  related: ("layers", "SDMLayer", )
)

In this tutorial, we will work on a dataset of observations of the Ring Ouzel (_Turdus torquatus_) in Switzerland. The purpose of the tutorial is to introduce most of the concepts that are important when working with `SpeciesDistributionToolkit`, by conducting an analysis from start to finish.

We are very much going for breadth, not depth; in particular, this tutorial does not cover any of the theory about species distributions or species distribution models.

At many points throughout the tutorial, there will be links to other vignettes in this manual. They are not meant to be read immediately when they are mentionned, but rather consulted later on to get access to more options and choices for the analyses that are presented here.

```julia
using SpeciesDistributionToolkit
using Statistics
using PrettyTables
```

Most of the data types in `SpeciesDistributionToolkit` can be used with `Makie` for plotting. This is true for layers, polygons, and more. These are all documented in the "Manual" section of the documentation, under "Data visualization". To benefit from this integration, we will load the `CairoMakie` backend.

```julia
using CairoMakie
```

Whenever the names of functions in `SpeciesDistributionToolkit` are not distinctive enough, the functions are not exported. In order to simplify the syntax, declaring a const with a shortened name (as we did just before) is a valid solution, and also introduces no performance cost. This will happen in almost all vignettes.

```julia
const SDT = SpeciesDistributionToolkit
```

As in the rest of the manual, the code to produce the figures is hidden at first. This is because figure code is very verbose, and not specific to the package. Feel free to reveal the code for the figure if you want to see exactly how they are produced.

= Getting the data

We start by downloading a polygon that will be used to delineate our area of interest. For this tutorial, this will be the country of Szwitzerland.

```julia
aoi = getpolygon(PolygonData(NaturalEarth, Countries); resolution = 10)["Switzerland"]
```

There are several polygon providers that come built into the package, and they can be accessed via the "Datasets" menu in the navigation bar at the top of your screen. Some of these polyon providers are about administrative boundaries (GADM, Natural Earth, ESRI), but some others are about eco/bioregions.

To ensure that we only load the raster data that are within the range of our problem, we will first calculate the spatial extent of the polygon we just downloaded. The boundingbox function will work on any object that has spatial coordinates (occurrences, models, layers, etc), and return the bounding box in longitude/latitude.

```julia
extent = SDT.boundingbox(aoi)
```

We will now download the entire suite of 19 BIOCLIM data from the CHELSA2 database. Before downloading, we will look at the first three layers.

```julia
chelsa_bioclim = RasterData(CHELSA2, BioClim)
layers(chelsa_bioclim)[1:3]
```

We can also get their full-text descriptions:

```julia
[
    layerdescriptions(chelsa_bioclim)[l]
    for l in layers(chelsa_bioclim)[1:3]
]
```

We have enough information to download these layers, and load them in memory. It is important, whenever possible, to give a spatial extent (`boundingbox`) to the function to read layers. This avoids loading pretty voluminous data into memory when it is not strictly needed. Note that many methods can also take a polygon as an argument, in which case the bounding box will be automatically detected.

#calepin.elements.callout(kind: "note", title: [Data are saved locally])[
  Both polygons and raster data are saved locally, which means that the first download takes longer (the layers must be downloaded before they can be used), but subsequent reads are much faster.
]

The `SDMLayer` function is the main constructor for layers (and can also read from STAC catalogues and local files). When given a `RasterProvider`, it will download (or open) the relevant files. Note that we are passing the area of interest (as a polygon) as the second argument, so that the raster will only be returned within the boundingbox of this geometry.

```julia
L = Vector{SDMLayer{Float32}}(chelsa_bioclim, aoi);
```

#calepin.elements.callout(kind: "note", title: [Accessing raster data])[
  For more information about accessing raster data, refer to the vignette. All datasets (and the complete set of keyword options) are also listed in the navigation bar at the top of the screen.
]

When these layers are first downloaded, they will cover the entire extent of the bounding box:

#calepin.chunk(
  label: "fig-heatmap-uncropped",
  fig-caption: [Uncropped image],
  fig-alt-text: "Scatter plot of fuel efficiency against horsepower",
)[
```julia
f = Figure(; size = (600, 300))
ax = Axis(f[1, 1]; aspect = DataAspect())
heatmap!(ax, L[1]; colormap = :Greys)
hidespines!(ax)
hidedecorations!(ax)
current_figure()
```
]

We can mask the entire vector of layers with the polygon we use to define our area of interest. This operation will modify the data in place, so we do not create additional objects.

```julia
mask!(L, aoi);
```

We can see the results of this operation:

#calepin.chunk(
  label: "fig-heatmap-cropped",
  fig-caption: [Mileage and horsepower],
  fig-alt-text: "Scatter plot of fuel efficiency against horsepower",
)[
```julia
f = Figure(; size = (600, 300))
ax = Axis(f[1, 1]; aspect = DataAspect())
heatmap!(ax, L[1]; colormap = :Greys)
hidespines!(ax)
hidedecorations!(ax)
current_figure()
```
]

There is also a `trim` function, which will return a copy of the layers that are re-scaled so that they do not have empty rows/columns on either end. This is not required here, but may come in handy when doing more complex masking operations.

#calepin.elements.callout(kind: "note", title: [Masking layers])[
  Many objects can be masked with polygons, and there are additional methods to mask layers as well. Both are documented in their vignettes. Masking a vector of layers is always faster than masking several layers in a row, because the mask is only calculated once and then re-used.
]

We will now grab a dataset from GBIF, which is a list of all observations of _Turdus torquatus_ in Switzerland according to eBird. We will also grab a second dataset to test the model, which is the same species and country but uses iNaturalist data. Finally, we will get a representation of the species through the Phylopic API.
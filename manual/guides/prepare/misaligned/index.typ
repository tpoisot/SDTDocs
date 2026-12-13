#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Dealing with mismatched layers])
#show: usecase.with(
  related: (
    "burnin",
    "burnin!",
    "interpolate",
  ),
)

It may happen that not all layers we use are exactly, perfectly aligned. This vignette will list a few common cases and how to solve them.

= Bounding boxes are slightly off

When reading only a part of a layer, by using a polygon or a bounding box, it happens that the bounding box of the returned layer has a small error. This usually happens at some point when interacting with GDAL, and is something we have accepted as a fact of life.

Let's simulate this. First we grab some data:

```julia
aoi = getpolygon(PolygonData(OpenStreetMap, Places); place="Hérault")
temperature = SDMLayer(RasterData(CHELSA2, AverageTemperature), aoi)
mask!(temperature, aoi)
```

And then we make a copy of this data with a slightly off `x` value:

```julia
temp_shift = copy(temperature)
temp_shift.x = temp_shift.x .+ (eps(), eps())
```

We can check that the layers are _not_ compatible because their extents are different:

```julia
try
  SimpleSDMLayers._layers_are_compatible(temperature, temp_shift)
catch DifferentEastWestExtentError
  println("The layers have different x coordinates")
end
```

In this case, after _thoroughly_ ensuring that this is in fact just a small mistake, we can `reconcile` the two layers, and check that they are now compatible.

```julia
temp, temp_fixed = reconcile([temperature, temp_shift])
SimpleSDMLayers._layers_are_compatible(temp, temp_fixed)
```

The most common use case for this is to fix a vector of layers that are all from the same source, but where one has picked up a small error in its bounding box for reasons that are never fully clear to anyone.

= Grids are different

Different data sources may have different grids upon which the layers are projected. This is particularly common when dealing with layers from different projects.

If it is only the extent of the bounding box that differ, but the cell centers are at the same positions, then clipping the two layers is sufficient. When the two layers do not match (or have different projections), then we must rely on interpolation.

In this situation, we can use the method for `interpolate` that takes two layers as input.

Let us grab a map of bird richness over our study area:

```julia
birds = SDMLayer(
  RasterData(BiodiversityMapping, BirdRichness);
  SDT.boundingbox(aoi; padding=0.1)...
)
birds = convert(typeof(temperature), birds)
```

== Solution with interpolation

This layer also has a different projection, so the most effective approach is to first reproject it to the same dimensions as our temperature layer, and then mask it once we are fully confident that the two grids will line up. Note that this is kind of an extreme example here, as the spatial resolution for the bird layers is _much_ coarser than the resolution for the temperature data (and therefore will have plenty of artifacts).

```julia
interpolated_birds = interpolate(birds, temperature)
mask!(interpolated_birds, aoi)
SimpleSDMLayers._layers_are_compatible(interpolated_birds, temperature)
```

== Solution with indexing

We can adopt a more bare-bones solution, and simply look for the value that each cell in one layer has in the other layer.

```julia
refilled_birds = copy(temperature)
for ll in lonlat(temperature)
  refilled_birds[ll...] = birds[ll...]
end
SimpleSDMLayers._layers_are_compatible(refilled_birds, temperature)
```

= Differences in the mask between two layers

One last rather common issue is that two or more layers may have small differences in which cells are valued. This is extremely common when using projected climates, as the models will sometimes not report (or over-report) coastal pixels.

In this situation, we can rely on the fact that layers behave as sets, and we can generate a mask for the pixels they have in common, and the pixels that are unique to each. The operations `∪` (union, all pixels from _either_ layer are shown), `∩` (intersect, only pixels from _both_ layers), and `setdiff` (pixels unique to the first layer) are supported.

Let us simulate this by making a copy of our temperature network where the bottom 10% of temperatures are removed:

```julia
import Statistics
too_cold = Statistics.quantile(values(temperature), 0.1)
warmer = nodata(temperature, x -> x <= too_cold)
```

We can check that there are pixels that are unique to the original layer:

```julia
setdiff(temperature, warmer)
```

But that no pixels are unique to the second layer:

```julia
setdiff(warmer, temperature)
```

== Solution with a mask

We can solve this problem my masking the original layer so that it is only valued in the places where the second layer is also valued:

```julia
mask(temperature, temperature ∩ warmer)
```

This solution is likely to be the most relevant when dealing with climate data that lose pixels over time.

== Solution with a filler value

We can also use a method from `burnin` to fill every missing position with a specific value:

```julia
burnin(warmer, setdiff(temperature, warmer), 0.0)
```

The outcome is the _opposite_ of the previous solution, as we _add_ a specific value to the pixels that are not represented. This was inspired by a situation during a workshop where coastal pixels with an elevation of 0 were not included in a layer, which resulted in a mis-match with temperature data.
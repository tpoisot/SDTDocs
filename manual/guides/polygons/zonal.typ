#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Zonal operations])
#show: usecase.with(related: ("byzone", "mosaic",))

Polygons (and other geometries) can be used to perform zonal operations.

```julia
import Statistics
```

We will grab a map of ecoregions, organized by biomes #cite(<dine17ecore>), from Namibia and Botswana:

```julia
countries = getpolygon(PolygonData(NaturalEarth, Countries))
aoi = countries["Namibia"] + countries["Botswana"]
ecoregions = intersect(aoi, getpolygon(PolygonData(Resolve, Ecoregions)))
```

Zonal statistics require that we define a property which will be used for the aggregation of spatial information. We can inspect the available ones with:

```julia
uniqueproperties(ecoregions)
```

In addition, we will grab a layer for cultivated and managed vegetation #cite(<tuan14globa>):

```julia
l = 7
L = SDMLayer(RasterData(EarthEnv, LandCover), ecoregions; layer=l, full=false)
layers(RasterData(EarthEnv, LandCover))[l]
```

As this is a large layer, for the sake of illustration, we will coarsen it quite considerably:

```julia
L = coarsen(Statistics.mean, L, (14, 14))
mask!(L, ecoregions)
```

= Polygon-aware mosaic

We can replace each pixel within a polygon by the application of the function within this polygon. For example, 

```julia
zones = mosaic(Statistics.mean, L, ecoregions, "Name")
nodata!(zones, iszero)
```

The last argument to `mosaic` is the property that is used for the aggregation, so any of the divisions for the feature collection could have been used.

```julia
keys(uniqueproperties(ecoregions))
```

This information is visualized in @fig-zonal-mosaic.

#calepin.chunk(
  label: "fig-zonal-mosaic",
  fig-device-format: "png",
  fig-caption: [Mosaic of mean cultivated vegetation coverage aggregated by ecoregion across Namibia and Botswana. Each ecoregion polygon is colored according to the average proportion of cultivated and managed vegetation within its boundaries (green color gradient). The black polygon boundaries delineate individual ecoregions from the `Resolve` dataset, allowing visualization of vegetation patterns across distinct ecological zones.],
  fig-alt-text: "Heat map showing zones with green color gradient and black ecoregion boundary lines",
)[
```julia
f = Figure()
ax = Axis(f[1,1], aspect=DataAspect())
hm = heatmap!(ax, zones, colormap=:Greens)
lines!(ax, ecoregions, color=:black)
Colorbar(f[1,2], hm)
hidespines!(ax)
hidedecorations!(ax)
current_figure()
```
]

= Zonal statistics

Rather than a layer, the `byzone` function returns the actual value. For example, we can look at the percent of cultivated vegetation across different categories of protection status:

```julia
sort(
    collect(byzone(Statistics.mean, L, ecoregions, "Status"));
    by = (x) -> x.second,
    rev = true,
)
```

Note that the properties for the division of the features is also reported directly, so it can be accessed (or wrapped into a `Dict`).
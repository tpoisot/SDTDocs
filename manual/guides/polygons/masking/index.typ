#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Masking and trimming])
#show: usecase.with(related: ("mask", "mask!", "trim"))

We can use polygons to mask layers and occurrence records. We will use landcover data from the #link("https://geobon.org/")[GEO BON] STAC catalogue, specifically, the shrubland cover #cite(<tuan14globa>).

```julia
aoi = getpolygon(PolygonData(OpenStreetMap, Places); place = "Idaho")
using STAC
biab = STAC.Catalog("https://stac.geobon.org/");
layer = SDMLayer(biab["earthenv_landcover"].items["class_5"].assets["class_5"]; SDT.boundingbox(aoi; padding=2.0)...)
```

We can check that this polygon is larger than the area we want:

```julia
#| fig-device-format: "png"
heatmap(layer; colormap = :Greens, axis = (; aspect = DataAspect()))
lines!(aoi; color = :black)
current_figure()
```

= Masking

We can now mask this layer according to the polygon.

```julia
mask!(layer, aoi)
```

The outcome is below. Note that we are using a mutating operation, but there is a version (`mask`) that returns a masked copy. Importantly, `mask` and `mask!` also work on vectors of layers.

```julia
#| fig-device-format: "png"
heatmap(layer; colormap = :Greens, axis = (; aspect = DataAspect()))
lines!(aoi; color = :black)
current_figure()
```

= Trimming

This is a much larger layer than we need! For this reason, we will trim it so that the empty areas are removed. The `trim` method works on a layer and will return a copy of it (as opposed to modifying it in place).

```julia
#| fig-device-format: "png"
heatmap(
    trim(layer);
    colormap = :Greens,
    axis = (; aspect = DataAspect()),
)
lines!(aoi; color = :black)
current_figure()
```

= Masking occurrences

Let's now get some occurrences. The demonstration data from `OccurrencesInterface` are records of sightings of bigfoot #cite(<lozi09predi>). These are useful data to think about species distribution modeling in slightly more abstract terms than using data on existing species, and slighty less abstract terms than simulated data #cite(<foxo24bigfo>).

```julia
records = mask(OccurrencesInterface.__demodata(), aoi)
```

The result is as follows:

```julia
#| fig-device-format: "png"
f, ax, plt = heatmap(
    trim(layer);
    colormap = :Greens,
    axis = (; aspect = DataAspect()),
)
scatter!(records; color = :orange, markersize = 8)
lines!(aoi; color = :black)
hidespines!(ax)
hidedecorations!(ax)
current_figure()
```

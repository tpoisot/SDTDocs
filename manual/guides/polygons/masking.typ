#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Masking and trimming])
#show: usecase.with(related: ("mask", "mask!", "trim"))

We can use polygons to mask layers and occurrence records.

```julia
aoi = getpolygon(PolygonData(OpenStreetMap, Places); place = "Idaho")
provider = RasterData(EarthEnv, LandCover)
layer = SDMLayer(
    provider, aoi;
    layer = "Shrubs"
)
```

We can check that this polygon is larger than the area we want, in @fig-polymask-first.

#calepin.chunk(
  label: "fig-polymask-first",
  fig-device-format: "png",
  fig-caption: [Result of intersecting multiple polygons.],
)[
  ```julia
  heatmap(layer; colormap = :Greens, axis = (; aspect = DataAspect()))
  lines!(aoi; color = :black)
  current_figure()
  ```
]

= Masking

We can now mask this layer according to the polygon.

```julia
mask!(layer, POL)
```

The outcome is in @fig-polymask-masked. Note that we are using a mutating operation, but there is a version (`mask`) that returns a masked copy. Importantly, `mask` and `mask!` also work on vectors of layers.

#calepin.chunk(
  label: "fig-polymask-masked",
  fig-device-format: "png",
  fig-caption: [Result of intersecting multiple polygons.],
)[
  ```julia
  heatmap(layer; colormap = :Greens, axis = (; aspect = DataAspect()))
  lines!(aoi; color = :black)
  current_figure()
  ```
]

= Trimming

This is a much larger layer than we need! For this reason, we will trim it so that the empty areas are removed. The `trim` method works on a layer and will return a copy of it (as opposed to modifying it in place). The outcome in in @fig-polymask-trim.

#calepin.chunk(
  label: "fig-polymask-trim",
  fig-device-format: "png",
  fig-caption: [Result of intersecting multiple polygons.],
)[
  ```julia
  heatmap(
      trim(layer);
      colormap = :Greens,
      axis = (; aspect = DataAspect()),
  )
  lines!(aoi; color = :black)
  current_figure()
  ```
]

= Masking occurrences

Let's now get some occurrences. The demonstration data from `OccurrencesInterface` are records of sightings of bigfoot #cite(<lozi09predi>). These are useful data to think about species distribution modeling in slightly more abstract terms than using data on existing species, and slighty less abstract terms than simulated data #cite(<foxo24bigfo>).

```julia
records = mask(OccurrencesInterface.__demodata(), aoi)
```

The result is given in @fig-polymask-occurrences.

#calepin.chunk(
  label: "fig-polymask-occurrences",
  fig-device-format: "png",
  fig-caption: [Result of intersecting multiple polygons.],
)[
  ```julia
  f, ax, plt = heatmap(
      SpeciesDistributionToolkit.trim(layer);
      colormap = :Greens,
      axis = (; aspect = DataAspect()),
  )
  scatter!(records; color = :orange, markersize = 8)
  lines!(aoi; color = :black)
  hidespines!(ax)
  hidedecorations!(ax)
  current_figure()
  ```
]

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

We can check that this polygon is larger than the area we want, in @fig-polymask-first.

#calepin.chunk(
  label: "fig-polymask-first",
  fig-device-format: "png",
  fig-caption: [Shrubland coverage layer for Idaho extracted at 30 arcsecond resolution. The heatmap displays the proportion of shrubs in each pixel with a green color gradient, while the black polygon boundary indicates the region of interest from OpenStreetMap. The layer extent is significantly larger than the target study area, necessitating masking and trimming operations.],
  fig-alt-text: "Heat map showing environmental layer with green gradient and polygon boundary in black",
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
mask!(layer, aoi)
```

The outcome is in @fig-polymask-masked. Note that we are using a mutating operation, but there is a version (`mask`) that returns a masked copy. Importantly, `mask` and `mask!` also work on vectors of layers.

#calepin.chunk(
  label: "fig-polymask-masked",
  fig-device-format: "png",
  fig-caption: [Shrubland coverage layer after masking to the Idaho polygon boundary. All pixels outside the polygon are hidden, while pixels within the study area retain their original shrubland coverage estimates shown in green.],
  fig-alt-text: "Heat map showing masked environmental layer with green colors inside polygon boundary in black",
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
  fig-caption: [The trimmed layer is substantially smaller and more efficient for storage and analysis, containing only the minimal rectangular bounding box that encompasses the masked study region. This operation preserves all valid data but reduces data size.],
  fig-alt-text: "Heat map showing trimmed masked layer with no empty areas around the data with black polygon boundary",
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
  fig-caption: [Integration of bigfoot occurrence records (orange dots). This combined visualization demonstrates the typical workflow for species distribution modeling, where occurrence data are matched with environmental predictors only within the area of interest.],
  fig-alt-text: "Heat map showing trimmed layer with orange dots representing species occurrences and black polygon boundary",
)[
  ```julia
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
]

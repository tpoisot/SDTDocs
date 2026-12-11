#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Coarsening layers])
#show: usecase.with(
  related: (
    "coarsen",
  ),
)

The `coarsen` operation can be used to decrease the size of a layer, in situations where one does not want to rely on `interpolate`.

We will import the `Statistics` standard library, to get access to `mean`, etc (which are all overloaded for layers).

```julia
import Statistics
```

We will illustrate this by getting the average temperature in january for the country of Panama, and reducing the size of this layer by aggregating cells together.

```julia
region = getpolygon(PolygonData(NaturalEarth, Countries); resolution = 10)["Panama"]
extent = SpeciesDistributionToolkit.boundingbox(region)
temperature = SDMLayer(RasterData(CHELSA2, AverageTemperature); extent...)
mask!(temperature, region)
```

To reduce the size of the layer, we must include a mask, which gives the size of the cells that will be merged to create a new cell. Here, we will merge 16 cells together.

```julia
coarse_temperature = coarsen(Statistics.mean, temperature, (4, 4))
```

#calepin.elements.callout(kind: "caution", title: [Size compatibility])[
  The number of cells on each size must a multiple of the coarsening window size. Otherwise, this would create cells with an uneven number of pixels, which by design we do not allow. This is a use-case for `interpolate`.
]

New pixels for which at least of the cells had a value will also have a value in the coarsened layer. If this is an issue (for example, look at coastlines in @fig-coarsen), you can use the `mask!` function after the coarsening.

#calepin.chunk(
  label: "fig-coarsen",
  fig-device-format: "png",
  fig-caption: [Coarsened temperature layer aggregated to lower resolution.],
  fig-alt-text: "Heat map showing coarsened temperature data with red to yellow color gradient and grey boundary lines",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1, 1]; aspect = DataAspect())
  hm = heatmap!(ax, coarse_temperature; colormap = :heat, colorrange = extrema(temperature))
  lines!(ax, region; color = :grey10)
  hidedecorations!(ax)
  hidespines!(ax)
  Colorbar(f[1, 2], hm; label = "Average temperature in jan. (°C)")
  current_figure()
  ```
]

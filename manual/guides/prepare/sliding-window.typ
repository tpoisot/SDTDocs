#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Sliding window])
#show: usecase.with(
  related: (
    "slidingwindow",
    "slidingwindow!",
  ),
)

Sliding windows analyses allow to aggregate data within a set distance from a pixel (expressed as a radius, in kilometers) and return this information in a new raster with the same dimension.

```julia
import Statistics
```

#calepin.elements.callout(kind: "tip", title: [Runtime])[
  This analysis requires to identify the pixels around a point that are a set distance from the centerpoint. Internally, the function does some half-smart geometry to figure out the minimum number of operations, but the time required to identify the pixels will scale with the raster resolution and size. The calculation will always use available threads, and runtime increases linearly with the _surface_ of the window.
]

We will illustrate this by getting the average temperature in january for the country of Panama, and identifying places that are coldspots, i.e. colder than their surroundings.

```julia
region = getpolygon(PolygonData(NaturalEarth, Countries); resolution = 10)["Panama"]
extent = SpeciesDistributionToolkit.boundingbox(region)
temperature = SDMLayer(RasterData(CHELSA2, AverageTemperature); extent...)
mask!(temperature, region)
```

= Sliding window

We will start by reporting the average temperature within a 12 km radius from any given point:

```julia
avg_12km = slidingwindow(Statistics.mean, temperature; radius = 12.0)
```

Note that the size of the output layer is the same as the input layer, because every pixel has been replaced by the value within its sliding window. The output is presented in @fig-sliding-12km. Regardless of the projection of the input layer, the radius of the window is given in kilometers.

#calepin.chunk(
  label: "fig-sliding-12km",
  fig-device-format: "png",
  fig-caption: [Temperature layer smoothed using a 12km radius sliding window.],
  fig-alt-text: "Heat map showing smoothed temperature data with magma color gradient and grey boundary lines",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1, 1]; aspect = DataAspect())
  hm = heatmap!(ax, avg_12km; colormap = :magma, colorrange = extrema(temperature))
  lines!(ax, region; color = :grey10)
  hidedecorations!(ax)
  hidespines!(ax)
  Colorbar(f[1, 2], hm; label = "Average temperature in jan. (°C)")
  current_figure()
  ```
]

= Sliding window with central value

To identify coldspots, it would be tempting to repeat this process for the standard deviation, and then combine these three layers into a z-score. But because of the need to identify neighboring pixels, this would be extremely ineffective.

Instead, we will use the `centervalue` keyword of `slidingwindow`, which requires that we use a function with two arguments: the value of the reference pixel, and the rest of the values.

```julia
zscore(x, v) = (x - Statistics.mean(v)) / Statistics.std(v)
```

We can now get the z-score of temperature around the point in a single call:

```julia
z_12km = slidingwindow(zscore, temperature; radius = 12.0, centervalue = true)
```

This layer can be plotted, in @fig-sliding-12km-z, to show which locations are colder/warmer than their surroundings.


#calepin.chunk(
  label: "fig-sliding-12km-z",
  fig-device-format: "png",
  fig-caption: [Z-score normalized temperature based on sliding window statistics.],
  fig-alt-text: "Heat map showing z-score normalized temperature with diverging color gradient and grey boundary lines",
)[
  ```julia
  f = Figure()
  ax = Axis(f[1, 1]; aspect = DataAspect())
  hm = heatmap!(ax, z_12km; colormap = Reverse(:RdYlBu), colorrange = (-1, 1))
  lines!(ax, region; color = :grey10)
  hidedecorations!(ax)
  hidespines!(ax)
  Colorbar(f[1, 2], hm; label = "Relative local temperature difference")  
  current_figure()
  ```
]

#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Masking data])
#show: usecase.with(
  related: (
    "nodata",
    "nodata!",
  ),
)

The process of masking refers to turning cells on a layer's grid to _off_, which will result in them being excluded from the analysis/display. This is accomplished using the `nodata`/`nodata!` functions. We will illustrate this using a layer of average january temperatures in the Laurentides region:

```julia
aoi = getpolygon(PolygonData(OpenStreetMap, Places); place = "Laurentides")
temperature = SDMLayer(RasterData(CHELSA2, AverageTemperature), aoi)
mask!(temperature, aoi)
```

The `nodata` function will turn every pixel that matches its second argument to off.

We can, for example, remove all of the outlier temperature values, that are not within the 5#super[th] and 95#super[th] quantiles:

```julia
import Statistics
m, M = Statistics.quantile(temperature, [0.05, 0.95])
no_extreme = nodata(temperature, v -> !(m <= v <= M))
```

When using a function, the pixels for which it evaluates as `true` will be turned off, so this behaves as the opposite of a function like `filter`.

```julia
#| label: "fig-nodata-quantiles",
#| fig-device-format: "png",
#| fig-caption: "Map with all pixels in the extreme 10% of the distribution turned off."
f = Figure()
ax = Axis(f[1,1], aspect=DataAspect())
poly!(ax, aoi, color=:red)
hm = heatmap!(ax, no_extreme)
lines!(ax, aoi, color=:black)
hidespines!(ax)
hidedecorations!(ax)
current_figure()
```

The second argument can also be a value (for example, `nodata(layer, false)` is common for Boolean layers), or a function that needs to evaluate to a Boolean.


```julia
missing_value = nodata(temperature, rand(unique(temperature)))
```

```julia
#| label: "fig-nodata-value",
#| fig-device-format: "png",
#| fig-caption: "Map with all pixels in the extreme 10% of the distribution turned off."
f = Figure()
ax = Axis(f[1,1], aspect=DataAspect())
poly!(ax, aoi, color=:red)
hm = heatmap!(ax, missing_value)
lines!(ax, aoi, color=:black)
hidespines!(ax)
hidedecorations!(ax)
current_figure()
```

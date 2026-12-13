#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Splitting a layer in tiles])
#show: usecase.with(related: ("tiles",))

The purpose of this vignette is to demonstrate how we can use the `tiles` function to split a layer into smaller units, which is useful when we are dealing with a problem that can be parallelized.

```julia
aoi = getpolygon(PolygonData(OpenStreetMap, Places); place="Ile de France")
dataprovider = RasterData(CHELSA2, AverageTemperature)
L = SDMLayer(dataprovider, aoi)
mask!(L, aoi)
```

The `tile` function simple takes an argument which is the number of tiles to generate alongside either axis:

```julia
t = tiles(L, (4, 5))
```

We can look at the outcome of the tiling (each tile gets its own colormap) in @fig-tiles.

```julia
#| label: "fig-tiles"
#| fig-device-format: "png"
#| fig-caption: "Overview of the tiles, where each tile is given its own colorscheme in order to identify where the original layer was split."
import Random
c = Random.shuffle(Makie.categorical_colors(:tab20, length(t)))
f = Figure()
ax = Axis(f[1,1], aspect=DataAspect())
for i in eachindex(t)
  heatmap!(ax, t[i], colormap=[:white, c[i]], colorrange=extrema(L))
end
lines!(ax, aoi, color=:black)
hidespines!(ax)
hidedecorations!(ax)
current_figure()
```

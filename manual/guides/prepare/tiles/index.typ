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

#calepin.elements.callout(kind: "warning", title: [Bug])[
  There is currently a bug that results in the wrong bounding boxes for the tiles. This will be solved soon.
]

The `tile` function simple takes an argument which is the number of tiles to generate alongside either axis:

```julia
t = tiles(L, (3, 3))
```

We can look at the outcome of the tiling (each tile gets its own colormap) in @fig-tiles.

```julia
#| label: "fig-tiles"
#| fig-device-format: "png"
#| fig-caption: "Projection of the input layers after the PCA."
f = Figure()
ax = Axis(f[1,1], aspect=DataAspect())
c = Makie.categorical_colors(:tab20, length(t))
for i in eachindex(t)
  heatmap!(ax, t[i], colormap=[:white, c[i]], colorrange=extrema(L))
end
lines!(ax, aoi, color=:black)
current_figure()
```

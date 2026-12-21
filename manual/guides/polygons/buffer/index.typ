#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Lines and buffers])
#show: usecase.with(related: ("buffer", "simplify",))

We can turn linear vector data (`Line` and `MultiLine`) into polygons using the `buffer` function.

We will illustrate this by grabbing some data on the course of a river from `OpenStreetMap`:

```julia
river = getpolygon(PolygonData(OpenStreetMap, Places); place="Saint Lawrence River")
landmass = clip(
    getpolygon(PolygonData(NaturalEarth, Land)),
    SDT.boundingbox(river; padding=0.5)
)
```

We can check the content of this object:

```julia
uniqueproperties(river)
```

And more importantly, the type of the feature that we returned this way:

```julia
typeof(river.features[1])
```

Note that the `Line` and `MultiLine` objects can be plotted, but only support the `line`/`lines!` methods.

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
poly!(ax, landmass, color=:grey98)
lines!(ax, river, color=:blue, linewidth=2, linestyle=:dash)
lines!(ax, landmass, color=:black)
tightlimits!(ax)
current_figure()
```

Linear geometries can be turned into polygons with `buffer`, which takes an argument giving the size of the buffer _in degrees_. The `buffer` method can be applied to any `FeatureCollection` or `Feature` that contains a linear geometry.

```julia
river_poly = buffer(river, 0.5)
river_poly = intersect(river_poly, landmass)
```

This is useful to work on a layer in the vincinity of an object that is not itself a polygon:

```julia
#| fig-device-format: "png"
L = SDMLayer(RasterData(CHELSA2, AverageTemperature), river_poly)
mask!(L, river_poly)
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
poly!(ax, landmass, color=:grey98)
heatmap!(ax, L, colormap=:dense)
lines!(ax, river, color=:blue, linewidth=2, linestyle=:dash)
lines!(ax, river_poly, color=:blue, linewidth=1, linestyle=:dot)
lines!(ax, landmass, color=:black)
current_figure()
```

Note also that the `buffer` function can work on a non-linear object:

```julia
laurentides = getpolygon(PolygonData(OpenStreetMap, Places); place="Laurentides")
laurentides_buffer = buffer(laurentides, 0.2)
```

This is useful when, for example, training a model on an area that is slightly larger than the area we want to make predictions on.

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
lines!(ax, laurentides, color=:black)
lines!(ax, laurentides_buffer, color=:black, linestyle=:dash)
current_figure()
```

The `buffer` methods all accept a `tolerance` argument, which is `0.0` by default. When a tolerance is given, the buffered polygon will be passed to `simplify`:

```julia
river_poly_raw = buffer(river, 1.2; tolerance=0.0)
river_poly_simplified = buffer(river, 1.2; tolerance=1e-3)
```

This is _almost always required_ when generating polygons for GBIF queries, and the tolerance argument can be fine-tuned.

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
lines!(ax, river_poly_raw, color=:black)
lines!(ax, river_poly_simplified, color=:red, linestyle=:dash)
current_figure()
```

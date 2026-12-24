#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [geoBoundaries])
#show: usecase.with(
  related: ("GeoBoundaries", "Countries"),
)

The `GeoBoundaries` provider #cite(<runf20geobo>) offers acces to country and
lower-level administrative areas. This is a more reliable alternative to `GADM`,
but with less metadata than `ESRI`.

This provider takes a `level` keyword (from `0` to `5`, where `0` is the
country-level data), a `country` keyword (three-letter ISO country code), and
`simplified` (default to `false`) to retrieve a smaller file.

= Countries

`Countries` (and their nested internal areas) are the only data type supported
by `GeoBoundaries`.

The default level is `0`, which returns the country shape:; we get the
simplified shape to have a light file, but the default is to return the full
polygon.

```julia
pol = getpolygon(
    PolygonData(GeoBoundaries, Countries);
    country="CHE",
    level=0,
    simplified=true
)
```

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
lines!(ax, pol, color=:black)
hidedecorations!(ax)
hidespines!(ax)
current_figure()
```

When querying at a finer administative level, all the sub-divisions are returned.

```julia
pol1 = getpolygon(
    PolygonData(GeoBoundaries, Countries);
    country="CHE",
    level=1,
    simplified=true
)
```

The name of the division in the original database is mapped to the name property
in the feature collection, so we can access the features this way:

```julia
pol1["Aargau"]
```

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
poly!(ax, pol1["Aargau"], color=:grey70)
lines!(ax, pol1, color=:black)
lines!(ax, pol1["Aargau"], color=:red)
hidedecorations!(ax)
hidespines!(ax)
current_figure()
```

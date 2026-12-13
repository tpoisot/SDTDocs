#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Reclassifying values in a layer])
#show: usecase.with(
  related: (
    "reclassify",
  ),
)

Turning a layer into categorical data (or more replacement-based workflows) can be achieved with the `reclassify` function. We will get some slope data #cite(<amat18suite>) from the BON in a Box STAC catalogue #cite(<grif26bon>) in order to produce a map of slope categories for hiking. This is not directly related to species distribution modeling, but hiking is nice, so data-driven hiking? Super nice.

In practice, this approach is very useful to define categorical areas of habitat suitability, or to turn the outcome of connectivity anaylises into discrete dispersal potential categories.

```julia
using STAC
biab = STAC.Catalog("https://stac.geobon.org/");
aoi = getpolygon(PolygonData(OpenStreetMap, Places); place="Vermont")
slope = SDMLayer(biab["earthenv_topography"].items["slope"].assets["slope"]; SDT.boundingbox(aoi)...)
mask!(slope, aoi)
```

The data are in degree, and so we can express it in grade (as in, rise over run), with a simple transformation:

```julia
to_grade = d -> tan(d * π / 180.) * 100
grade = to_grade.(slope)
```

We want to produce a map where the categorires are gentle (0 to 5%), moderate (5 to 10%), steep (10 to 15%), very steep (15 to 25%), and life-choices questioning (25% and up), which will get a score from 0 to 4.

The `reclassify` function takes a layer as input, and then arbitarily many _pairs_  as arguments. The pairs all map a function to a value, and all pixels where the function evaluates to `true` will be replaced by the value. Functions are evaluated in the order where they are given, and the pixels that never evaluate to `true` are masked.

Our grade scoring scheme is therefore:

```julia
classes = reclassify(
  grade,
  (g -> 0 <= g < 5) => 0,
  (g -> 5 <= g < 10) => 1,
  (g -> 10 <= g < 15) => 2,
  (g -> 15 <= g < 25) => 3,
  (g -> g >= 25) => 4
)
```

We can now come up with a map of slope categories, in @fig-reclassify-slope.

```julia
#| label: "fig-reclassify-slope"
#| fig-device-format: "png"
#| fig-caption: "Reclassified map of slope, where ranges of grade have been assigned a discrete category."
colors = cgrad(:linear_wcmr_100_45_c42_n256, 5, categorical = true)
f = Figure()
ax = Axis(f[1,1], aspect=DataAspect())
heatmap!(ax, classes, colorrange=(0, 4), colormap=colors)
lines!(ax, aoi, color=:black)
hidespines!(ax)
hidedecorations!(ax)
Legend(
    f[1, 2],
    [
        PolyElement(; color=colors[i], strokecolor=:black, strokewidth=1) for
        i in 1:5
    ],
    ["Gentle", "Moderate", "Steep", "Very steep", "Extreme"];
    orientation=:vertical,
    nbanks=1,
    framevisible=false
)
current_figure()
```

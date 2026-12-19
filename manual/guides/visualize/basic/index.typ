#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Basic plots])
#show: usecase

SDT supports integration with the `Makie` plotting package. In this page, we describe the basic types of plots that are supported.

= Single layer

```julia
aoi = getpolygon(PolygonData(OpenStreetMap, Places); place = "Laurentides")
data_prov = RasterData(CHELSA2, BioClim)
temperature, precipitation = Vector{SDMLayer{Float32}}(
  data_prov, aoi;
  layers = [1, 12]
)
mask!([temperature, precipitation], aoi)
```

Layers are matrices, so they support the usual types of plots. By far the one we use the most is `heatmap`:

```julia
#| fig-device-format: "png"
heatmap(
  temperature;
  colormap = :YlGnBu,
  axis=(;
    aspect = DataAspect()
  )
)
```

Additional plot types like `contour`, `contourf`, and `surface` also work out of the box.

Figures that work on a vector will also automatically work on a layer, such as `hist`, `density`, `stephist`, and `ecdfplot`.

```julia
#| fig-device-format: "png"
stephist(
  temperature;
  color = :black,
  bins=55
)
```

= Two layers

Plots that take two vectors will work when given two layers, and will default to the equivalent of a scatterplot. This is the case for `hexbin` and `scatter`.

```julia
#| fig-device-format: "png"
hexbin(
  temperature, precipitation;
  colormap = :lapaz,
  bins = 55,
  axis=(;
    xlabel = "Temperature",
    ylabel = "Precipitation"
  )
)
```

= Occurrences

Occurrences, when they have a spatial coordinate, can be used directly in plots that end up being scatterplots, like `scatter` and `hexbin`.

```julia
#| fig-device-format: "png"
occ = OccurrencesInterface.__demodata()
scatter(occ; color = :darkgreen)
```

Because `SDM` and related models, when they have coordinates, behave as occurrences, they can be plotted in the same way. This can lead to more relevant visualizations:

```julia
#| fig-device-format: "png"
model = SDM(RawData, NaiveBayes, SDeMo.__demodata()...)
f = Figure()
ax = Axis(f[1, 1]; aspect = DataAspect())
scatter!(
    ax,
    presences(model);
    color = :white,
    strokecolor = :orange,
    strokewidth = 1,
    label = "Presences",
)
scatter!(
    ax,
    absences(model);
    color = :white,
    strokecolor = :teal,
    strokewidth = 0.5,
    markersize = 5,
    label = "Absences",
)
axislegend(ax; position = :lt)
hidespines!(ax)
hidedecorations!(ax)
current_figure()
```

= Polygons

Polygons support `lines` and `poly`:

```julia
regions = getpolygon(PolygonData(OneEarth, Bioregions))["Region" => "Central America"]
landmass = getpolygon(PolygonData(NaturalEarth, Land))
regions = intersect(regions, landmass)
```

By default, each polygon will get its colors from the current color cycle:

```julia
#| fig-device-format: "png"
poly(regions)
```

This is true for lines as well, and in both cases this behavior can be changed by giving a `color` argument to the plot:

```julia
#| fig-device-format: "png"
poly(regions; color=:palegreen)
```

Because the polygons carry information with them (especially when they are a `FeatureCollection`), this can be used to build interesting visualizations quite easily:

```julia
#| fig-device-format: "png"
poly(regions; color = :grey90, label = "Central America region")
lines!(regions; color = :grey10, label = "Central America region")
poly!(regions["Subregion" => "Caribbean"]; color = :lime, label = "Caribbean sub-region")
lines!(
    regions["Subregion" => "Caribbean"];
    color = :darkgreen,
    label = "Caribbean sub-region",
)
axislegend(; unique = true, merge = true, position = :lb)
hidedecorations!(current_axis())
hidespines!(current_axis())
current_figure()
```
#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Graticules])
#show: usecase.with(related: ("reproject", "clip", ))

The package has functions to deal with graticules when plotting maps. In order to demonstrate this, we will plot a map of average temperature in January in Algeria.

```julia
landmass = getpolygon(PolygonData(NaturalEarth, Land); resolution = 10)
aoi = getpolygon(PolygonData(NaturalEarth, Countries); resolution = 10)["Algeria"]
landmass = clip(landmass, SDT.boundingbox(aoi, padding=2.0))
```

```julia
temperature = SDMLayer(RasterData(CHELSA2, AverageTemperature), aoi)
mask!(temperature, aoi)
```

Graticules are used when we want to reflect the correct data projection, so we will generate an ortho projection for the region of interest.

```julia
bb = SDT.boundingbox(aoi)
proj = "+proj=ortho +lon_0=$((bb.right + bb.left)/2) +lat_0=$((bb.top + bb.bottom)/2)"
temperature_projected = interpolate(temperature; dest = proj, newsize=(600, 600))
```

Note that we also re-sample the layer to a coarser resolution, in order to speed up the plotting.

= Drawing the grid

The graticule grid can be constructed from a layer:

```julia
#| label: "fig-graticule-grid",
#| fig-device-format: "png",
#| fig-caption: "Graticule grid using the projection of the input layer."
graticulegrid(temperature_projected)
hidedecorations!(current_axis())
hidespines!(current_axis())
current_figure()
```

This is *not* an axis, even though it looks like one, and indeed accepts a lot of the same parameters as an axis:

```julia
#| label: "fig-graticule-grid-tweaks",
#| fig-device-format: "png",
#| fig-caption: "Graticule grid with changes to the grid color, width, and style."
graticulegrid(
    temperature_projected;
    xgridvisible = false,
    ygridcolor = :pink,
    ygridwidth = 6,
    ygridstyle = :dashdot,
)
hidedecorations!(current_axis())
hidespines!(current_axis())
current_figure()
```

The graticulegrid also has a few additional attributes, like `dms` to transform coordinates to degree, miniutes, second, `backgroundcolor` to specify a color for the grid, and `alpha` to set the background transparency. In addition, the `labels` keyword is used to specify which spines receive a label. It must be given as a symbol with one or more of `l`, `r`, `b`, or `t` or as `nothing`.

```julia
#| label: "fig-graticule-grid-background",
#| fig-device-format: "png",
#| fig-caption: "Graticule grid with coordinates in degree, minutes, seconds, and a background color."
graticulegrid(temperature_projected; dms = true, backgroundcolor = :skyblue, alpha = 0.4, labels = :br)
hidedecorations!(current_axis())
hidespines!(current_axis())
current_figure()
```

As the labels on the side are text, Makie will not adjust the axis limits in order to make it fit. We can use the `enlargelimits!` function, which expands the limits by a scaling factor in either direction.

```julia
#| label: "fig-graticule-grid-enlarged",
#| fig-device-format: "png",
#| fig-caption: "Graticule grid with axes enlarged to fit the text labels for coordinates."
enlargelimits!(current_axis(); x = 0.1, y = 0.2)
current_figure()
```

If there are too many or too few ticks, you can use the `minticks`, `ticks`, and `maxticks` (prefaced by `x` or `y`) to tweak the behavior of the tick algorithm:

```julia
#| label: "fig-graticule-grid-ticks",
#| fig-device-format: "png",
#| fig-caption: "Graticule grid with the number of ticks on the x axis changed."
graticulegrid(
    itemp;
    dms = true,
    backgroundcolor = :skyblue,
    alpha = 0.2,
    xminticks = 2,
    xmaxticks = 4,
)
hidedecorations!(current_axis())
hidespines!(current_axis())
enlargelimits!(current_axis(); x = 0.15)
current_figure()
```

Note that here, we are building the graticule grid by giving the layer directly. In practice, we can build graticule grids by giving a bounding box and a projection, such as for example the full landmass extent:

```julia
graticule = (SDT.boundingbox(landmass), projection(temperature_projected))
```

This can be splatted into the `graticulegrid` function:

```julia
#| label: "fig-graticule-grid-splatted",
#| fig-device-format: "png",
#| fig-caption: "Graticule grid constructed from a bounding box and a projection. This is useful in the cases where one needs to plot a surface that is larger than the information available in the layers."
graticulegrid(graticule...; dms = true)
hidedecorations!(current_axis())
hidespines!(current_axis())
enlargelimits!(current_axis(); x = 0.15)
current_figure()
```

= Drawing the box

The second step of the process is to add a box around the graticule grid. This is done with the `graticulebox` method and uses the same basic input as `graticulegrid`:

```julia
#| label: "fig-graticule-box",
#| fig-device-format: "png",
#| fig-caption: "Graticule box, which serves as a limit to the graticule."
graticulebox!(graticule...)
current_figure()
```

Although this is still *not* an axis, this function takes most of the arguments related to drawing spines:

```julia
#| label: "fig-graticule-spines",
#| fig-device-format: "png",
#| fig-caption: "Graticule box with changes to the spine width and visibility."
graticulebox(
    graticule...;
    leftspinecolor = :pink,
    bottomspinevisible = false,
    spinewidth = 2,
    topspinecolor = :lime,
)
hidedecorations!(current_axis())
hidespines!(current_axis())
current_figure()
```

= Putting it all together

We will now use these functions to draw a map of Algeria.

The first step is to reproject the landmass:

```julia
clip_land = reproject(clip(landmass, first(graticule)), proj)
```

We will now setup the background of the map, and add the reprojected polygon for the landmass on top:

```julia
#| label: "fig-graticule-with-poly",
#| fig-device-format: "png",
#| fig-caption: "Graticule grid with the landmass polygon overlaid."
f = Figure()
ax = Axis(f[1, 1]; aspect = DataAspect())
graticulegrid!(
    ax,
    graticule...;
    labels = :lb,
    backgroundcolor = :azure,
    xgridstyle = :dash,
    ygridstyle = :dash,
    xgridcolor = :grey60,
    ygridcolor = :grey60,
    dms = true,
)
poly!(ax, clip_land, color=:grey60)
hidespines!(ax)
hidedecorations!(ax)
enlargelimits!(ax; x = 0.12, y = 0.10)
current_figure()
```

We can now plot the temperature data, add the country borders, and finally show the graticule box:

```julia
#| label: "fig-graticule-with-layer",
#| fig-device-format: "png",
#| fig-caption: "Map with the addition of the layer, as well as landmass and region of interest boundaries."
hm = heatmap!(ax, temperature_projected; colormap = :thermal)
lines!(ax, clip_land; color = :grey10, linewidth = 1)
lines!(ax, reproject(aoi, proj); color = :grey10, linewidth = 1.2)
graticulebox!(ax, graticule...; spinewidth = 1.5)
current_figure()
```

The rest is a simple application of finishing touches:


```julia
#| label: "fig-graticule-full",
#| fig-device-format: "png",
#| fig-caption: "Final map with the full information."
ax.title = "Average jan. temperature"
ax.subtitle = "Sources: NaturalEarth / CHELSA v2.1"
ax.titlealign = :left
Colorbar(
    f[1, 2],
    hm;
    height = Relative(0.7),
    label = "Temperature (°C)",
    vertical = true,
)
current_figure()
```

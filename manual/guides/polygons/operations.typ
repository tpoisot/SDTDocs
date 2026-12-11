#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Operations on polygons])
#show: usecase.with(related: ("add", "subtract", "intersect",))

Polygons can be manipulated with various different operations: (1) adding, which returns the union of polygons, (2) subtracting, which returns the difference between two polygons, (3) intersecting, which returns the regions both polygons contain, and (4) inverting, which takes a single polygon and returns a new polygon that encloses all the area within the original polygons bounding box that is not contained in the original polygons.

In this vignette, we are using "polygon" as a generic term, which in practice covers polygons, multipolygons, features, and feature collections.

```julia
const OSM = PolygonData(OpenStreetMap, Places)
```

= Adding polygons

Polygons can be added together to yield a new polygon:

```julia
texas = getpolygon(OSM; place = "Texas")
oklahoma = getpolygon(OSM; place = "Oklahoma")
tex_and_ok = add(texas, oklahoma)
```

In @fig-polygon-add, we can see the output of this operation:

#calepin.chunk(
  label: "fig-polygon-add",
  fig-device-format: "png",
  fig-caption: [Result of adding two polygons. Note that the limit between the two is added to the figure, but only for illustration.],
  fig-alt-text: "Map showing two merged polygon regions in tan color with internal boundary shown as grey line",
)[
```julia
f, ax, pl = poly(tex_and_ok; color = :moccasin)
lines!(texas; color = :grey50, linewidth = 0.5)
lines!(tex_and_ok; color = :orange)
hidedecorations!(ax)
hidespines!(ax)
current_figure()
```
]

Of course, we can get the same result with the much simpler `+` operation:

```julia
texas + oklahoma
```

= Joining polygons

While `add` will create a single polygon, it is often useful to merge several geometries together without losing the individual components.

This the `vcat`  operation:

```julia
louisiana = getpolygon(OSM; place = "Louisiana")
merged = vcat(texas, oklahoma, louisiana)
```

In @fig-polygon-vcat, we can see that the boundaries between the items have been preserved.

#calepin.chunk(
  label: "fig-polygon-vcat",
  fig-device-format: "png",
  fig-caption: [Result of merging three polygons. The boundaries between polygons are conserved.],
  fig-alt-text: "Map showing three merged polygon regions in tan color with internal boundaries preserved and shown in orange",
)[
```julia
f, ax, pl = poly(merged; color = :moccasin)
lines!(merged; color = :orange)
hidedecorations!(ax)
hidespines!(ax)
current_figure()
```
]

= Subtracting polygons

We subtract polygons in a similar way. The method `subtract(x, y)` removes the area contained in `y` from `x`. It is also accessible through `-`.

For example, let's remove the two largest metropolitan regions from Texas:

```julia
dallas = getpolygon(OSM; place = "Dallas")
houston = getpolygon(OSM; place = "Houston")
rural_texas = texas - (dallas + houston)
```

The output is presented in @fig-polygon-subtract. Note that the addition of polygons also works for polygons that are not contiguous.

#calepin.chunk(
  label: "fig-polygon-subtract",
  fig-device-format: "png",
  fig-caption: [Result of subtracting polygons.],
  fig-alt-text: "Map showing Texas polygon in tan with two removed areas (cities) shown in grey",
)[
```julia
f, ax, pl = poly(rural_texas; color = :moccasin)
poly!(dallas; color = :grey90)
poly!(houston; color = :grey90)
lines!(rural_texas; color = :orange)
hidedecorations!(ax)
hidespines!(ax)
current_figure()
```
]

= Intersecting polygons

We can also use the `intersect` method to extract the region where two polygons intersect.

As an example, let's consider trying to make a map of Texas, which different polygons corresponding to different ecoregions. We'll start by downloading the EPA North America level 3 ecoregions

```julia
ecoregions = getpolygon(PolygonData(EPA, Ecoregions); level = 2)
```

We can intersect this with a reference polygon:

```julia
tx_ecoregions = intersect(texas, ecoregions)
```

The output of this is presented in @fig-polygon-intersect.

#calepin.chunk(
  label: "fig-polygon-intersect",
  fig-device-format: "png",
  fig-caption: [Result of intersecting multiple polygons.],
  fig-alt-text: "Map showing multiple ecoregion polygons in Texas colored with different colors and black boundary lines",
)[
```julia
c = cgrad(:batlow10, length(tx_ecoregions); categorical = true)
f = Figure()
ax = Axis(f[1, 1]; aspect = DataAspect())
for (i, ecoregion) in enumerate(tx_ecoregions)
    poly!(ax, ecoregion; label = titlecase(ecoregion.properties["Name"]), color = c[i])
end
lines!(ax, tx_ecoregions; color = :black)
hidedecorations!(ax)
hidespines!(ax)
Legend(f[2, 1], ax; framevisible = false, nbanks = 2, tellwidth = false, tellheight = false)
rowsize!(f.layout, 2, Relative(0.2))
current_figure()
```
]

= Intersecting with a bounding box

This is done with the `clip` operation:

```julia
bbox = (left = -100.0, right = -95.0, bottom = 27.5, top = 32.5)
tx_clip = clip(tx_ecoregions, bbox)
```

The output is in @fig-polygon-clip.

#calepin.chunk(
  label: "fig-polygon-clip",
  fig-device-format: "png",
  fig-caption: [Result of intersecting multiple polygons, then clipping to a boundingbox.],
  fig-alt-text: "Map showing clipped ecoregion polygons in Texas with different colors within a bounded area",
)[
```julia
c = cgrad(:batlow10, length(tx_clip); categorical = true)
f = Figure()
ax = Axis(f[1, 1]; aspect = DataAspect())
for (i, ecoregion) in enumerate(tx_clip)
    poly!(ax, ecoregion; label = titlecase(ecoregion.properties["Name"]), color = c[i])
end
lines!(ax, tx_clip; color = :black)
hidedecorations!(ax)
hidespines!(ax)
Legend(f[2, 1], ax; framevisible = false, nbanks = 2, tellwidth = false, tellheight = false)
rowsize!(f.layout, 2, Relative(0.2))
current_figure()
```
]
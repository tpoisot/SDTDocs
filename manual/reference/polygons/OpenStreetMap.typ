#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Open Street Map])
#show: usecase.with(
  related: ("OpenStreetMap","Countries","Places"),
)

Polygons can be retrieved through the #link("https://nominatim.openstreetmap.org/ui/search.html")[OpenStreetMap nominatim API], which is a very convenient way to get information from free-text queries.

We will also grab the `NaturalEarth` landmass data to provide additional information on the figures.

```julia
lnd = getpolygon(PolygonData(NaturalEarth, Land))
```

= Place

The most generic way to access `OpenStreetMap` data is through the `Places` provider, which requires a `place` argument to the `getpolygon` method. This is important as we are not dealing with a static provider, but instead we are dynamically querying a database.

```julia
osmpol = getpolygon(PolygonData(OpenStreetMap, Places); place="Alps")
```


#calepin.elements.callout(kind: "note", title: [Storage of OSM polygons])[
  OSM polygons are still stored locally when they are first retrieved, using a combination of query string and query additional arguments.
]

The returned object is a `FeatureCollection` with its OSM metadata:

```julia
uniqueproperties(osmpol)
```

#calepin.chunk(
  label: "fig-osm-alps",
  fig-device-format: "png",
  fig-caption: [Mountain range boundaries retrieved from `OpenStreetMap` polygon data for the Alps region. The polygon boundary is shown in red overlaid on the landmass background (grey).],
  fig-alt-text: "Map showing the Alps region boundary in red with landmass in grey retrieved from OpenStreetMap data",
)[
```julia
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
poly!(ax, clip(lnd, SDT.boundingbox(osmpol; padding=1.0)), color=:grey90)
lines!(ax, clip(lnd, SDT.boundingbox(osmpol; padding=1.0)), color=:grey10)
lines!(ax, osmpol, color=:red)
tightlimits!(ax)
current_figure()
```
]

= Country-level data

The `OpenStreetMap` provider can be used to get information about countries. This is a more specific query than the generic `Places` data type, as we internally rely on API queries that will (attempt to) limit the search to country-like areas.

Countries and contested areas

#calepin.elements.callout(kind: "important", title: ["Countries" and contested areas])[
  "Country" (and other parameters in OSM API searches) do not necessarilly mean that the returned entity is a country; for example, "state" is often used as a level 1 administrative division even if they are locally called something different. The `ESRI` provider has explicit information about contested areas.
]

Because OSM is not a static provider, but instead returns the polygon based on a query, the getpolygon function must be called with additional arguments that specify the query. When accessing a `Country` dataset, the additional argument must be `country`.

```julia
osmpol = getpolygon(PolygonData(OpenStreetMap, Countries); country="Malaysia")
```

It is _very important_ to note that the polygons are returned _including territorial waters_ at the national level (though not consistently at the infra-national level), as should be obvious from @fig-osm-malaysia-raw.

#calepin.chunk(
  label: "fig-osm-malaysia-raw",
  fig-device-format: "png",
  fig-caption: [Political boundary of Malaysia as obtained directly from `OpenStreetMap`, showing that territorial waters and maritime claims are included in the polygon geometry.],
  fig-alt-text: "Map showing Malaysia's polygon boundary in red from OpenStreetMap including both land and territorial waters",
)[
```julia
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
poly!(ax, clip(lnd, SDT.boundingbox(osmpol; padding=1.0)), color=:grey90)
lines!(ax, clip(lnd, SDT.boundingbox(osmpol; padding=1.0)), color=:grey10)
lines!(ax, osmpol, color=:red)
tightlimits!(ax)
current_figure()
```
]

As usual, we can intersect these polygons with other sources of information (here, the `NaturalEarth` landmass) to clip them. We illustrate this in @fig-osm-malaysia-clipped.

#calepin.chunk(
  label: "fig-osm-malaysia-clipped",
  fig-device-format: "png",
  fig-caption: [Malaysia's political boundary after clipping to the natural landmass derived from the Natural Earth dataset. The red solid line shows the resulting terrestrial boundary, while the dashed line indicates the original extent of territorial waters that were removed.],
  fig-alt-text: "Map showing Malaysia's polygon clipped to only landmass with red solid boundary and dashed outline showing territorial waters removed",
)[
```julia
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
poly!(ax, clip(lnd, SDT.boundingbox(osmpol; padding=1.0)), color=:grey90)
poly!(ax, intersect(lnd, osmpol), color=(:red, 0.4))
lines!(ax, clip(lnd, SDT.boundingbox(osmpol; padding=1.0)), color=:grey10)
lines!(ax, osmpol, color=:red, linestyle=:dash)
tightlimits!(ax)
current_figure()
```
]
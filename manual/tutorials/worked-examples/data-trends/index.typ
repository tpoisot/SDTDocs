#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Trends in biodiversity data])
#show: usecase.with(related: ("buffer", "simplify", "wkt"))

In this vignette, we will look at the integration between polygon data types and the retrieval of information from GBIF, in order to produce a map of observations alongisde the banks of a river, and describe some temporal trends.

= Collecting riverway data

The first step is to grab some waterway information using the `OpenStreetMap` data provider.

```julia
rivers = ["Rivière Rigaud", "Rivière Rigaud Est"]
river = [
    getpolygon(PolygonData(OpenStreetMap, Places); place=r)
    for r in rivers
]
```

These data are returned as linear vector information, and we will then turn them into a polygon, which represents a buffer area for which we want to collect GBIF information:

```julia
area = add([buffer(r, 0.01) for r in river]...)
```

This relies on a two polygon operations: the `buffer`, which turns a line intoa polygon, and the `add` operation which merges the different polygon data together.

We will also collect some landmass information:

```julia
landmass = getpolygon(PolygonData(NaturalEarth, Land))
landmass = clip(landmass, SDT.boundingbox(area; padding=0.01))
area = intersect(area, landmass)
```

= Searching for occurrence data

We would like to, ideally, not collect too much observations, and for this reason, we will turn our buffered area into a geometry for the GBIF API to use. But there is a problem: the GBIF API (rightfully) does not like geometries that are too complex. We can use the `tolerance` argument of the `buffer` function to generate a simplified polygon (internally, this actually calls the `simplify` function).

```julia
simplified_area = buffer(area, 0.015; tolerance=1e-2)
```

It is a good idea to tweak the parameters until all of our search area is included in the simplified shape, and the simplified shape is not too complex:

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
lines!.(ax, river, color=:blue, linewidth=2)
lines!(ax, area, color=:black)
lines!(ax, simplified_area, color=:black, linestyle=:dash)
tightlimits!(ax)
hidedecorations!(ax)
hidespines!(ax)
current_figure()
```

GBIF expects the geometry to be given as a string representing the WKT, we will also generate it at this point. That being said -- the GBIF API is very particular about only accepting `POLYGON` and `MULTIPOLYGON` data, as #link("https://techdocs.gbif.org/en/openapi/v1/occurrence#/Searching%20occurrences/searchOccurrence")[described in their documentation]. Furthermore, GBIF only accepts a _single_ feature -- to make sure this is the case, we will pass the first feature of our simplified area to the `wkt` function:

```julia
search_geom = wkt(first(simplified_area.features))
println(length(search_geom))
```

#calepin.elements.callout(kind: "tip", title: [What if there are multiple areas?])[
  There are a few solutions. You can make two queries, or figure out the boundingbox of the multiple areas, and then mask the occurrences using the actual area.
]

At this point, we can retrieve our records (only from the _iNaturalist_ dataset):

```julia
records = GBIF.occurrences(
    "geometry" => search_geom,
    "occurrenceStatus" => "DETECTED",
    "datasetKey" => "50c9509d-22c7-4a22-a47d-8c48425ef4a7",
    "limit" => 300
);
while length(records) < count(records)
    occurrences!(records);
end
```

#calepin.elements.callout(kind: "important", title: [Streaming data from GBIF])[
  Using the API here is fine because this is an illustration, but for real work, we must rely on the download feature, which simply consist of copying and pasting the WKT into the GBIF website.
]

Not all of these records are actually in our area of interest, so we will mask everything that is not actually relevant:

```julia
records_in_range = mask(records, area)
length(records_in_range)
```

= Mapping the distribution of data

We now have enough information to map the data according to the kingdom of each observation:

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; aspect=DataAspect())
poly!(landmass, color=:grey96)
poly!(area, color=:grey90)
for kingdom in ["Animalia", "Plantae", "Fungi"]
    k_records = filter(x -> x.taxon.kingdom.first == kingdom, records_in_range)
    scatter!(k_records, markersize=6, label=kingdom)
end
lines!.(ax, river, color=:black)
lines!(area, color=:grey20, linestyle=:dot)
lines!(ax, landmass, color=:grey10)
axislegend(ax; position=:rb)
tightlimits!(ax)
current_figure()
```

= Temporal trends in observations of plants

Because the records from GBIF are iterable, we can filter only the observations of plants:

```julia
plants = filter(x -> x.taxon.kingdom.first == "Plantae", records_in_range)
```

Not all of these observations will have a date or a time, so we will remove them, and then we will count how many observations were collected for each month:

```julia
import Dates
mth = Dates.month.(filter(!ismissing, [plant.date for plant in plants]))
by_mth = [count(mth .== m) for m in 1:12]
```

At this time, we can make a figure that shows the number of observations throughout the year:

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1,1]; xticks = (1:12, Dates.monthabbr.(1:12)), ylabel="Number of observations")
scatterlines!(ax, 1:12, by_mth, color=:darkgreen, markercolor=:white, strokewidth=2, strokecolor=:darkgreen, markersize=12, linestyle=:dash)
ylims!(ax, 0, 90)
current_figure()
```

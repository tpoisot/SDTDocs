#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Occurrence data from GBIF])
#show: usecase.with(
  related: (
    "taxon",
    "occurrences",
    "occurrences!",
  ),
)

The central way to  get occurrence data is to rely on the #link("https://www.gbif.org/")[Global Biodiversity Information Facility]. We support this approach through several mechanisms: downloading datasets (the recommended way), reading from local data, and using the streaming API.

```julia
using SpeciesDistributionToolkit
using CairoMakie
using DataFrames
```

= Downloading an existing dataset

The correct way to consume a large amount of GBIF data is to get them through the download mechanism, in particular to ensure that the data contributors can be cited. We will get a downloaded dataset by using its DOI:

```julia
occ = GBIF.download("10.15468/dl.ttnmj9")
length(occ)
```

The occurrences are returned as an `Occurrences` object from the `OccurrencesInterface` package. Note that the GBIF file is also downloaded to the directory from which the script is being called, so you can inspect the raw data. When using a dataset identifier instead of a dataset DOI, the data will not be re-downloaded unless you also use the `force=true` keyword.

#calepin.elements.callout(kind: "tip", title: [Data formats])[
  Datasets can be in the simple (CSV) or Darwin Core formats. For the later, only the occurrence section will be used.
]

If you want to know the dataset identifier for a given DOI, you can use the `doi` function.

We will get the list of unique taxa contained within this data download:

```julia
tax = unique(entity(occ))
```

We can make a map with a subset of these observations:

#calepin.chunk(
  label: "fig-gbif-hexbin",
  fig-device-format: "png",
  fig-caption: [TK],
)[
```julia
coast = getpolygon(PolygonData(NaturalEarth, Land))
bbox = SpeciesDistributionToolkit.boundingbox(occ; padding = 3.0)
fig = Figure()
ax = Axis(fig[1, 1]; aspect = DataAspect())
poly!(ax, coast; color = :lightgrey)
xlims!(ax, bbox.left, bbox.right)
ylims!(ax, bbox.bottom, bbox.top)
hexbin!(
    ax,
    filter(o -> startswith("Procyon lotor")(entity(o)), elements(occ));
    bins = 300,
    colormap = :linear_worb_100_25_c53_n256,
    colorscale = log10,
)
lines!(ax, coast; color = :grey)
current_figure()
```
]

= Using local data archives

= Using the API

#calepin.elements.callout(kind: "important", title: [Should you use the API?])[
  In short, probably not. A core principle of responsible use of GBIF data is to ensure that the data producers can be credited. This, in turns, makes relying on a dataset ID or DOI the prefered way to retrieve GBIF data. The API is supported because it can be useful to iterate without having to first build a dataset, but *must not* be used for research.
]

== Identifying a taxa

The first step is to understand how GBIF represents the taxonomic information. The `taxon` function will take a string (or a GBIF taxonomic ID, but most people tend to call species by their names...) and return a representation of this taxon.

```julia
species = taxon("Sitta whiteheadi")
```

An interesting property of the GBIF API is that it returns the full taxonomic information, so we can for example check the phylum of this species:

```julia
species.phylum
```

This is simply a pair that maps the plain text taxonomic name to its GBIF identifier.

== Search parameters

Now that we are fairly confident that we have the right animal, we can start setting up some search parameters. The search parameters are not given as keyword arguments, but as a vector of pairs (there is a reason, and it is not sufficiently important to spend a paragraph on at this point). We will limit our search to France and Italy (the species is endemic to Corsica), retrieve occurrences 300 at a time (the maximum allowed by the GBIF API), and only focus on georeferences observations. Of course, we only care about the places where the observations represent a presence, so we will use the `occurrenceStatus` flag to get these records only.

```julia
query = [
    "hasCoordinate" => true,
    "country" => "FR",
    "country" => "IT",
    "limit" => 300,
    "occurrenceStatus" => "PRESENT",
];
```

#calepin.elements.callout(kind: "note", title: [Occurrene status])[
  The package will automatically handle `PRESENT` and `DETECTED` as signifying the presence of the species. This is not a problem when working with pre-defined datasets.
]

== Query occurrence data

We have enough information to start our search of occurrences:

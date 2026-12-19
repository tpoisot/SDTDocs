#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Occurrence data from GBIF])
#show: usecase.with(
  related: (
    "GBIF.download",
    "GBIF.localarchive",
    "taxon",
    "occurrences",
    "occurrences!",
  ),
)

The central way to  get occurrence data is to rely on the #link("https://www.gbif.org/")[Global Biodiversity Information Facility]. We support this approach through several mechanisms: downloading datasets (the recommended way), reading from local data, and using the streaming API.

We will have to convert some data to a `DataFrame`, so we will load the package right away.

```julia
using DataFrames
```

= Downloading an existing dataset

The correct way to consume a large amount of GBIF data is to get them through the download mechanism, in particular to ensure that the data contributors can be cited. We will get a downloaded dataset by using its DOI:

```julia
occ = GBIF.download("10.15468/dl.ttnmj9");
```

We can get more information about a dataset from its DOI:

```julia
GBIF.download("10.15468/dl.ttnmj9")
```

Note that instead of the DOI, `GBIF.download` also accepts the unique identifier of the GBIF dataset (this actually is more efficient to use, as it removes the need to resolve the DOI in order to identify the dataset).

#calepin.elements.callout(kind: "important", title: [GBIF data formats])[
  The `download` function accepts both the "Simple" and "Darwin Core" formats of datasets.
]

The occurrences are returned as an `Occurrences` object from the `OccurrencesInterface` package. Note that the GBIF file is also downloaded to the directory from which the script is being called, so you can inspect the raw data.

#calepin.elements.callout(kind: "tip", title: [Local files and downloads])[
  It is good practice to add the local downloads to `.gitignore` so they are not re-distributed alongside the code. As long as the data are loaded from your code, anyone can re-donwload them the first time the code runs.
]

We will get the list of unique taxa contained within this data download:

```julia
tax = unique(entity(occ))
```

We will make a map with the number of observations for Procyon lotor:

```julia
#| fig-device-format: "png"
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
hidedecorations!(ax)
current_figure()
```

The path in which the dataset is stored can be set with the `path` keyword, and we can optionally force the dataset to be re-downloaded with `force=true` (`false` by default).



= Using local data archives

You can download data from GBIF yourself, and load them with `GBIF.localarchive`, which simply needs to point to a file path. This is what `GBIF.download` does internally. Note that using `GBIF.download` with a dataset ID and `force=false` (the default) will skip the download and read the local archive directly. We think this is the most effective / convenient way to interact with GBIF downloads.

If you want these data as a `DataFrame`, you can pass the output of `GBIF.localarchive` to the `DataFrame` constructor.

= Using the API

Using the APi requires to pick a target taxon, set up query parameters, and then perform the actual query.

#calepin.elements.callout(kind: "important", title: [GBIF streaming API])[
  We think you should not use the GBIF API for any serious work. This makes it a lot more difficult to cite data, this is less flexible than curating your own occurrences through the website, and this is a waste of network resources. The API is useful to grab a handful of occurrences in order to experiment, but we encourage you to not rely on it as your primary data collection mechanism.
]

== Finding the taxon

The first step is to understand how GBIF represents the taxonomic information. The `taxon` function will take a string (or a GBIF taxonomic ID, but most people tend to call species by their names...) and return a representation of this taxon.

```julia
species = taxon("Sitta whiteheadi")
```

An interesting property of the GBIF API is that it returns the full taxonomic information, so we can for example check the phylum of this species:

```julia
species.phylum
```

== Search parameters

Now that we are fairly confident that we have the right animal, we can start setting up some search parameters. The search parameters are not given as keyword arguments, but as a vector of pairs (there is a reason, and it is not sufficiently important to spend a paragraph on at this point). We will limit our search to France and Italy (the species is endemic to Corsica), retrieve occurrences 300 at a time (the maximum allowed by the GBIF API), and only focus on georeferences observations. Of course, we only care about the places where the observations represent a presence, so we will use the "occurrenceStatus" flag to get these records only.

```julia
query = [
    "hasCoordinate" => true,
    "country" => "FR",
    "country" => "IT",
    "limit" => 300,
    "occurrenceStatus" => "PRESENT",
]
```

== Query occurrence data

We have enough information to start our search of occurrences:

```julia
places = occurrences(species, query...);
```

This step is doing a few important things. First, it is using the taxon object to filter the results of the API query, so that we will only get observations associated to this taxon. Second, it is bundling the query parameters to the object, so that we can modify it with subsequent requests. Internally, it is also keeping track of the total number of results, in order to retrieve them sequentially. Retrieving results sequentially is useful if you want to perform some operations while you collet results, for example check that you have enough data, and stop querying the API.

We can count the total number of observations known to GBIF with `count`:

```julia
count(places)
```

Similarly, we can count how many we actually have with `length`:

```julia
length(places)
```

The package is setup so that the entire array of observations is allocated when we establish contact with the API for the first time, but we can only view the results we have actually retrieved (this is, indeed, because the records are exposed to the user as a `view`).

As we know the current and total number of points, we can do a little looping to get all occurrences. Note that the GBIF streaming API has a hard limit at 200000 records, and that querying this amount of data using the streaming API is woefully inefficient. For data volumes above 10000 observations, the suggested solution is to rely on the download interface on GBIF.

As we know the current and total number of points, we can do a little looping to get all occurrences. Note that the GBIF streaming API has a hard limit at 200000 records, and that querying this amount of data using the streaming API is woefully inefficient. For data volumes above 10000 observations, the suggested solution is to rely on the download interface on GBIF.

```julia
while length(places) < count(places)
    occurrences!(places);
end
```

== Get infornmation from data

When this is done, we can have a look at the countries in which the observations were made:

```julia
sort(unique([place.country for place in places]))
```

We can also establish the time of the first and last observations:

```julia
extrema(filter(!ismissing, [place.date for place in places]))
```

Note that the fields have been parsed into `DateTime` objects, and not as strings.

Finally, the package implements the interface to `Tables.jl`, so that we may write:

```julia
first(
  select(
    DataFrame(places),
    [
      :key, :publishingCountry, :country,
      :latitude, :longitude, :date
    ]
  ),
  10
)
```
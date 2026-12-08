#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Occurrence data from GBIF])
#show: usecase.with(
  related: (
    "GBIF.download",
    "taxon",
    "occurrences",
    "occurrences!",
  ),
)

The central way to  get occurrence data is to rely on the #link("https://www.gbif.org/")[Global Biodiversity Information Facility]. We support this approach through several mechanisms: downloading datasets (the recommended way), reading from local data, and using the streaming API.

```julia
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
  fig-caption: [Hexagonal binning visualization of _Procyon lotor_ occurrences from GBIF.],
  fig-alt-text: "Hexagonal binned density map showing distribution of raccoon occurrence records with log-scale color mapping",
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

*TBA*

= Using the API

*TBA*
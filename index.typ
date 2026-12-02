#import ".calepin/calepin.typ" as calepin

#set document(title: [Species Distribution Toolkit])
#metadata((title: "Home", translation_key: "home")) <website-metadata>

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fenced-chunks: true,
)

#let target = sys.inputs.at("calepin-target", default: "paged")

#show: body => {
  if target == "html" {
    body
  } else {
    body
  }
}

#title()

`SpeciesDistributionToolkit.jl` (_SDT_ for short) is a collection of packages for species distribution modeling and biodiversity research, for the #link("https://julialang.org/")[Julia] programming language. It is built and maintained by the _Laboratoire d'Écologie Prédictive et Interprétable pour la Crise de la Biodiversité_ (#link("https://epic-biodiversity.org/")[ÉPIC Biodiversity]).

This package is now used in #link("https://boninabox.geobon.org/index")[pipelines in BON in a Box], #link("https://geobon.org/")[GEOBON]'s project to automate the calculation and representation of the #link("https://www.cbd.int/gbf")[post-2020 GBF indicators]. See the #link("https://boninabox.geobon.org/tool-detail?id=236")[BON in a Box tool page].

#calepin.elements.callout(kind: "note", title: [Where to start?])[
  In order to get an overview of most of what the package offers, we suggest reading the #link("/manual/tutorials/getting-started.html")[Getting Started] tutorial. It has a number of links to other manual pages and use-cases.
]

This documentation is organized accordingto the #link("https://diataxis.fr/")[Diátaxis] principles: the _tutorials_ provide an overview of actual analyses and worked-out examples enabled by the package; the how-to _guides_ present information related to accomplish a specific goal; the _explanations_ discuss concepts and design choices throughout the package; finally, the _reference_ section is a list of information about data sources models.

= Installation and updates

The package is published in the Julia general repository, and can be installed with:

```julia
#| eval: false
import Pkg
Pkg.add("SpeciesDistributionToolkit")
```

This will automatically install all the sub-packages.

#calepin.elements.callout(kind: "warning", title: [Julia compatibility])[
  This package relies on `GeoJSON`. Until it is re-written to use the modern Julia JSON toolkit, we are limited to Julia v. 1.12. There is an issue on this problem #link("https://github.com/JuliaGeo/GeoJSON.jl/issues/105")[here].
]

To help with dependency management, we suggest that the `compat` entry in the `Project.toml` file of your project should be:

```toml
#| eval: false
[compat]
SpeciesDistributionToolkit = "1"
```

This will ensure that all releases of the `v1.x.x` series will be compatible with your project. Because the modules all internally rely on this same compatibility rule, you can get the latest releases of everything with:

```julia
#| eval: false
import Pkg
Pkg.update() 
```

All version of the package that share a major version number (1 for now) will always be fully interoperable, and maintain backwards compatibility.

= Contents of the manual

This section of the manual presents short capsules about getting you to achieve a simple, well-defined task. Although there is some discussion of design elements for the various packages, this is not the documentation; instead, you can think of this section as a collection of snippets to re-use to build your own analysis. The vignettes also introduce, when relevant, some variations around how to perform a given task. The documentation (and complete list of functions) for each component package is accessible through the Ecosystem tab in the navigation bar.

Most manual pages end with a list of the documentation of the most important functions used. The first two sections of the manual (use cases) are more fleshed out tutorials, that are meant to illustrate how the package works. It is not a terrible idea to read them first, and then to take a deeper dive into the more detailed explanations.

If you have a question about how to achieve a specific task, feel free to #link("https://github.com/PoisotLab/SpeciesDistributionToolkit.jl/discussions/categories/ideas")[share it in the Discussion page], so we can add it to the manual.

= Citation

If you use the package, please cite #cite(<pois25julia>, form: "prose"), where we introduce the entire toolkit, and (ideally, if the number of citations is not an issue) #cite(<dans21simpl>, form: "prose"), where we introduced some of the component packages. We suggest using the following sentence in the methods:

#quote(block: true)[
  Analyses were conducted using version *1.X.Y* of the _Species Distribution Toolkit_ package for _Julia_ version *1.Z* @dans21simpl @pois25julia.
]

You can obtain the current version of the toolkit with `pkgversion(SpeciesDistributionToolkit)`, and the Julia version with `versioninfo()`. The package follows semantic versioning, so it is good practice to cite the major, minor, and patch release numbers.

= Current released versions

This documentation is re-generated on every new release of the top-level package, or of any of the component packages. The table belows provides a list of the specific version for all the packages, in the version of the documentation you are currently browsing.

```julia
#| echo: false
#| results: "hidden"
using SpeciesDistributionToolkit
```

#let jl = calepin.inline.with("julia")

#table(
  columns: 3,
  table.header(
    [Package], [Description], [Version]
  ),
  [`SpeciesDistributionToolkit`], [Main level -- this is the package you should load], [#jl[`println(string(pkgversion(SpeciesDistributionToolkit)))`]],
  [`Fauxcurrences`], [Generation of mock occurrences with known spatial structure], [#jl[`println(string(pkgversion(Fauxcurrences)))`]],
  [`GBIF`], [Interaction with GBIF API for streaming and download], [#jl[`println(string(pkgversion(GBIF)))`]],
  [`OccurrencesInterface`], [Streamlines the exchange of occurrence data between analysis steps], [#jl[`println(string(pkgversion(OccurrencesInterface)))`]],
  [`Phylopic`], [Interaction with the Phylopic images], [#jl[`println(string(pkgversion(Phylopic)))`]],
  [`PseudoAbsences`], [Generation of pseudo absences and background points], [#jl[`println(string(pkgversion(PseudoAbsences)))`]],
  [`SDeMo`], [Species Distribution Models with interpretable machine learning], [#jl[`println(string(pkgversion(SDeMo)))`]],
  [`SimpleSDMDatasets`], [Access to raster datasets], [#jl[`println(string(pkgversion(SimpleSDMDatasets)))`]],
  [`SimpleSDMLayers`], [Representation and handling of raster data], [#jl[`println(string(pkgversion(SimpleSDMLayers)))`]],
  [`SimpleSDMPolygons`], [Access to polygon datasets], [#jl[`println(string(pkgversion(SimpleSDMPolygons)))`]],
)


#bibliography("/references.bib", style: "frontiers")
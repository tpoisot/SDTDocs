#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Installation and citation])
#show: usecase


The package is published in the Julia general repository, and can be installed with:

```julia
#| eval: false
import Pkg
Pkg.add("SpeciesDistributionToolkit")
```

This will automatically install all the sub-packages.

#calepin.elements.callout(kind: "important", title: [GeoJSON compatibility])[
  SDT relies on `GeoJSON`. Until it is re-written to use the modern Julia JSON toolkit instead of the deprecated `JSON3` package, installation with Julia v. 1.12 is a lot more straightforward. There is an issue on this problem #link("https://github.com/JuliaGeo/GeoJSON.jl/issues/105")[here]. SDT works with all Julia releases starting from the current long-term supported version, but in order to avoid dependency conflict, we recommend to add it to the project _before_ any other packages.
]

= Citation

If you use the package, please cite #cite(<pois25julia>, form: "prose"), where we introduce the entire toolkit, and (ideally, if the number of citations is not an issue) #cite(<dans21simpl>, form: "prose"), where we introduced some of the component packages. We suggest using the following sentence in the methods:

#quote(block: true)[
  Analyses were conducted using version *1.X.Y* of the _Species Distribution Toolkit_ package for _Julia_ version *1.Z* @dans21simpl @pois25julia.
]

You can obtain the current version of the toolkit with `pkgversion(SpeciesDistributionToolkit)`, and the Julia version with `versioninfo()`. The package follows semantic versioning, so it is good practice to cite the major, minor, and patch release numbers.

= Versioning

To help with dependency management, we suggest that the `compat` entry in the `Project.toml` file of your project should be:

```toml
#| eval: false
#| script: false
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

= A note on visualization

The packages all provide their own extensions for the #link("https://makie.org/website/")[Makie] plotting ecosystem. All the figures in the manual are generated with `CairoMakie`, but have not been thoroughly tested with other backends. It is very unlikely that you will get most use out of `SpeciesDistributionToolkit` without also using `Makie`.

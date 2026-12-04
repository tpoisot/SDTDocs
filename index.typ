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

= Contents of the manual

#calepin.elements.callout(kind: "note", title: [How to cite])[
  If you use the package, please cite #cite(<pois25julia>, form: "prose"), where we introduce the entire toolkit, and (ideally, if the number of citations is not an issue) #cite(<dans21simpl>, form: "prose"), where we introduced some of the component packages. We suggest using the following sentence in the methods:

  #quote(block: true)[
    Analyses were conducted using version *1.X.Y* of the _Species Distribution Toolkit_ package for _Julia_ version *1.Z* @dans21simpl @pois25julia.
  ]

  You can obtain the current version of the toolkit with `pkgversion(SpeciesDistributionToolkit)`, and the Julia version with `versioninfo()`. The package follows semantic versioning, so it is good practice to cite the major, minor, and patch release numbers.
]

This documentation is organized accordingto the #link("https://diataxis.fr/")[Diátaxis] principles: the _tutorials_ provide an overview of actual analyses and worked-out examples enabled by the package; the how-to _guides_ present information related to accomplish a specific goal; the _explanations_ discuss concepts and design choices throughout the package; finally, the _reference_ section is a list of information about data sources models.

If you have a question about how to achieve a specific task, feel free to #link("https://github.com/PoisotLab/SpeciesDistributionToolkit.jl/discussions/categories/ideas")[share it in the Discussion page], so we can add it to the manual.

#bibliography("/references.bib", style: "frontiers")

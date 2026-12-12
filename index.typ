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

This documentation is organized according to the #link("https://diataxis.fr/")[Diátaxis] principles, and this comes with a _suggested_ reading order.

The _tutorials_ provide an overview of actual analyses and worked-out examples enabled by the package. The first section of the tutorials is called "Start here", and we suggest you do! This will walk you through the installation, citation practices, and important advice about version management. After this, we will build our first model, to get a rapid overview of what working with `SpeciesDistributionToolkit` feels like.

The _guides_ are the main course of the manual, and present information related to accomplishing a specific goal. The sections are organized with key action verbs (_Get_ data, _Build_ models, _Visualize_ results), and the pages are usually short and to the point. This is where you may spend most of your time, and these pages will usually embed the documentation of the core functions.

The _explanations_ discuss concepts and design choices throughout the package. Some of the concepts are discussed in a very opinionated way; this package is built by a research group, primarily _for_ use in this research group, and we have strong opinions about what makes an analysis _al dente_. This section is currently under construction.

Finally, the _reference_ section is a list of information about data sources, models, as well as advice for more advanced uses of the package (including supporting new transformers or models).

If you have a question about how to achieve a specific task, feel free to #link("https://github.com/PoisotLab/SpeciesDistributionToolkit.jl/discussions/categories/ideas")[share it in the Discussion page], so we can add it to the manual.
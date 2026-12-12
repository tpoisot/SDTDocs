#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [The packages ecosystem])
#show: usecase

`SpeciesDistributionToolkit` is built as a collection of packages, which are all dedicated to doing one "family" of things. The ecosystem as it currently exists is described in the following flowchart:

#raw(
  read("/manual/explanations/toolkit/ecosystem-map.d2"),
  block: true,
  lang: "d2"
)

Generally speaking, the packages do not have many dependencies, except with `OccurrencesInterface` and `SimpleSDMLayers`, as they provide the core data representations for the entire ecosystem. Most of the functionalities are provided through interfaces, multiple dispatch, and methods overloading. As a result, the number of methods one would actually need to use should remain fairly limited (but these methods can work on a sometimes very large combination of inputs).

= Extensions

We support integration with other packages through the extension mechanism. The most common one is to write a `Makie` extension, and all packages who export a data representation should directly support plotting.

We also provide integrations for the following packages:
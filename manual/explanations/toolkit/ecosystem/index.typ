#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [The SDT ecosystem])
#show: usecase

`SpeciesDistributionToolkit` is built as a collection of packages, which are all dedicated to doing one "family" of things. The ecosystem as it currently exists is described in the following flowchart:

#raw(
  read("/manual/explanations/toolkit/ecosystem/map.d2"),
  block: true,
  lang: "d2"
)

Generally speaking, the packages do not have many dependencies, except with `OccurrencesInterface` and `SimpleSDMLayers`, as they provide the core data representations for the entire ecosystem. Most of the functionalities are provided through interfaces, multiple dispatch, and methods overloading. As a result, the number of methods one would actually need to use should remain fairly limited (but these methods can work on a sometimes very large combination of inputs).

= Integration

TBA

= Extensions

We support integration with other packages through the extension mechanism. The most common is to have a `Makie` extension, as all packages who export a data representation should directly support plotting.

Broadly speaking, our stance on extensions is that if there is an established package that supports a specific operation, that this operation is relevant and reasonably common when applied to species distribution data, we will write an extension that will aim to respect the syntax of the package we extend. The rationale behind this decision is that we want SDT data to "feel" like the objects usually handled with the packages we extend.
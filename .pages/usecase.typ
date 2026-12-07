#import "/.calepin/calepin.typ" as calepin

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fig-device-format: "png",
  fig-width: "100%",
  fenced-chunks: true,
)

#let target = sys.inputs.at("calepin-target", default: "paged")

#let usecase(
  related: (),
  body,
) = {

  ```julia
  #|results: "hidden"
  #|echo: false
  import Random; Random.seed!(1312)
  using SpeciesDistributionToolkit
  const SDT = SpeciesDistributionToolkit
  using CairoMakie
  ```

  title()

  body

  // This block will render the related docstrings -- this is not the most
  // elegant solution, but this essentially get the docstring as markdown, and
  // then converts them to a typst output which is shown as is
  if related.len() > 0 {
    [
      = Related documentation

      // This is loading the docstring generator, which is a code block we need in order to turn the markdown documentation into typst content. The script it stored in assets, and exports a single function called docstring.
      #raw(read("/assets/docstring.jl"), block: true, lang: "julia")

    ]

    // Now we loop through everything that is listed as a related documentation, and we turn it into a typst text
    for ds in related {
      heading(level: 2)[#raw(ds)]

      raw(
        "#| label: \"lst-docstring-" + ds + "\"\n#|results: \"typst\"\n#|echo: false\ndocstring(" + ds + ")",
        lang: "julia",
        block: true,
      )
    }
  }

  context {
    if query(cite).len() > 0 {
      bibliography("/references.bib", style: "frontiers")
    }
  }
}

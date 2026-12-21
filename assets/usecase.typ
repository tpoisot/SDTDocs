#import "/.calepin/calepin.typ" as calepin
#import "/assets/docstring-template.typ": docstring

#calepin.setup(
  echo: true,
  eval: true,
  results: "verbatim",
  fig-device-format: "png",
  fig-width: "auto",
  fenced-chunks: true,
)

#let target = sys.inputs.at("calepin-target", default: "paged")

#let usecase(
  related: (),
  document: false,
  body,
) = {

  // This is loading the docstring generator, which is a code block we need in order to turn the markdown documentation into typst content. The script it stored in assets, and exports a single function called docstring.
  if (related.len() > 0) or document [
    #raw(read("/assets/docstring.jl"), block: true, lang: "julia")
  ]

  raw(read("/assets/setup.jl"), block: true, lang: "julia")

  title()

  body

  // Bibliography BEFORE docstrings
  context {
    if query(cite).len() > 0 {
      bibliography("/references.bib", style: "frontiers")
    }
  }

  // This block will render the related docstrings -- this is not the most
  // elegant solution, but this essentially get the docstring as markdown, and
  // then converts them to a typst output which is shown as is
  if related.len() > 0 {
    [
      = Related documentation
    ]

    // Now we loop through everything that is listed as a related documentation, and we turn it into a typst text
    for ds in related {
      raw(
        "#| label: \"lst-docstring-"
          + ds
          + "\"\n#|results-location: \"chunk\"\n#|results: \"typst\"\n#|echo: false\n#| script: false\ndocstring("
          + ds
          + ")",
        lang: "julia",
        block: true,
      )
    }
  }

}

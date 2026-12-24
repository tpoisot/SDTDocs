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
  document: none,
  body,
) = {
  // This is loading the docstring generator, which is a code block we need in
  // order to turn the markdown documentation into typst content. The script it
  // stored in assets, and exports a single function called docstring.
  if (related.len() > 0) or (document != none) [
    #raw(read("/assets/docstring.jl"), block: true, lang: "julia")
  ]
  // This is the function to load the package lib page
  if (document != none) [
    #raw(read("/assets/pkglib.jl"), block: true, lang: "julia")
  ]

  raw(read("/assets/setup.jl"), block: true, lang: "julia")

  title()

  body

  // This renders the package library
  if (document != none) {
    raw(
      "#|results: \"typst\"\n#|echo: false\n#| script: false\n" +
      "redirect_stdio(stdout=\"lib.typ\") do\n" +
      "  pkglib(" + document + ")\n" +
      "end\n" +
      "relative = replace(pwd(), dirname(Base.active_project()) => \"\")\n" +
      "println(\"#include \\\"$(relative)/lib.typ\\\"\")\n",
      lang: "julia",
      block: true,
    )
  }

  //

  // Bibliography BEFORE docstrings - only the title is conditional, otherwise
  // this messes up the references because this is a template
  context {
    bibliography(
      "/references.bib",
      style: "frontiers",
      title: if query(cite).len() > 0 { auto } else { none },
    )
  }

  // This block will render the related docstrings -- this is not the most
  // elegant solution, but this essentially get the docstring as markdown, and
  // then converts them to a typst output which is shown as is
  if (related.len() > 0) {
    [
      = Related documentation
    ]

    // Now we loop through everything that is listed as a related documentation,
    // and we turn it into a typst text
    for ds in related {
      raw(
        "#|results-location: \"chunk\"\n#|results: \"typst\"\n#|echo: false\n#| script: false\ndocstring("
          + ds
          + ")",
        lang: "julia",
        block: true,
      )
    }
  }
}

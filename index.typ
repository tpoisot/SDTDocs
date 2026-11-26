#import "@preview/calepin:0.1.0" as calepin

#set document(title: [Example Site])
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

This scaffold is a compact website that exercises Calepin's bundled themes.
Switch `theme` in `calepin.toml` between `calepin` and `academic` to compare the
same content in different layouts.

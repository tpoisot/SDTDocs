#let _pdf-target = sys.inputs.at("calepin-target", default: "paged") == "paged"

#show: body => {
  if _pdf-target {
    set page(margin: (x: 2.5cm, y: 2cm))
    set text(size: 10pt, fill: rgb("#444444"))
    [
      #grid(
        columns: (1.25cm, 1fr),
        column-gutter: 0.4cm,
        align: (center + horizon, left + horizon),
        image("/assets/logo.svg", width: 1.25cm),
        [
          #text(size: 16pt, weight: 600, fill: rgb("#1b5998"))[Species Distribution Toolkit]
          #linebreak()
          #text(size: 9pt, fill: rgb("#555555"))[Work with species distribution in Julia]
        ],
      )
      #v(1.5cm)
      #body
    ]
  } else {
    body
  }
}

{{ doc.body }}

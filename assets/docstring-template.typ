#let target = sys.inputs.at("calepin-target", default: "paged")

#let docstring(title: [TITLE], body, kind: none, package: none, source: none, empty: false, exported: true) = [
  #if target == "html" [
    #let export-class = if exported { "exported" } else { "unexported" }
    #let kind-class = if kind != none { kind } else { "kind-unknown" }
    #let kind-slug = if kind != none {
      "docstring-" + lower(str(kind).trim().replace(" ", "-"))
    } else {
      none
    }

    #let empty-class = if empty { "without-docstring" } else { "with-docstring" }

    #html.elem("details", attrs: ("class": "docstring " + export-class + " " + empty-class + " " + kind-class))[
      #html.elem("summary")[#title]
      #if empty {
        html.elem("div", attrs: (
          "class": "docstring-text",
        ))[
          #if kind == "constructor" {
            [*This constructor is undocumented*. It is very likely that the arguments required to use it, as well as any relevant information, are given in the documentation of the type it constructs.]
          } else {
            [*This docstring is currently empty*. This may be because the method is automatically generated and a more specific documentation exists, or because we have not written the docstring yet.]
          }
        ]
      } else {
        html.elem("div", attrs: ("class": "docstring-text"))[#body]
      }
      #if kind != none or package != none or source != none [
        #html.elem("div", attrs: ("class": "docstring-meta"))[
          #if kind != none [
            #let span-classes = ("docstring-type", kind-slug, export-class).filter(c => c != none).join(" ")
            #html.elem("span", attrs: ("class": span-classes))[#kind]
          ]
          #if package != none [
            #html.elem("span", attrs: ("class": "docstring-package"))[#package]
          ]
          #if source != none [
            #html.elem("a", attrs: (
              "href": source,
              "target": "_blank",
              "rel": "noopener noreferrer",
              "class": "docstring-source",
            ))[source]
          ]
        ]
      ]
    ]
  ] else [
    #strong(title)
    #quote(block: true)[
      #body
    ]
  ]
]

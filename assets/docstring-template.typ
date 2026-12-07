#let target = sys.inputs.at("calepin-target", default: "paged")

#let docstring(title: [TITLE], body, kind: none, package: none, source: none, exported: true) = [
  #if target == "html" [
    #let export-class = if exported { "exported" } else { "unexported" }
    #let kind-slug = if kind != none {
      "docstring-" + lower(str(kind).trim().replace(" ", "-"))
    } else {
      none
    }

    #html.elem("details", attrs: ("class": "docstring " + export-class))[
      #html.elem("summary")[#title]
      #html.elem("div", attrs: ("class": "docstring-text"))[#body]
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
            #html.elem("a", attrs: ("href": source, "target": "_blank", "rel": "noopener noreferrer", "class": "docstring-source"))[source]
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

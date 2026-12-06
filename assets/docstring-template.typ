#let target = sys.inputs.at("calepin-target", default: "paged")
#let docstring(title: [TITLE], body, binding-type: none, package: none, source: none) = (
  [
    #if target == "html" [
      #html.elem("details", attrs: ("class": "docstring"))[
        #html.elem("summary")[#title]
        #html.elem("div", attrs: ("class": "docstring-text"))[#body]
        #if binding-type != none or package != none or source != none [
          #html.elem("div", attrs: ("class": "docstring-meta"))[
            #if binding-type != none [
              #html.elem("span", attrs: ("class": "docstring-type"))[#binding-type]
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
)
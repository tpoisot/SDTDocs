#| echo: false
#| results: "hidden"
#| eval: true

using CommonMark
import Markdown
using SpeciesDistributionToolkit
import Base.Docs

parser = Parser()
enable!(parser, [TableRule(), MathRule(), FootnoteRule()])
function docstring(elem)
    # 1. Gather parentmodule plus every module that defines a method for `elem`
    mods = unique([parentmodule(elem); [m.module for m in methods(elem)]])
    _MOD_LIST = Module[
        SpeciesDistributionToolkit,
        SDeMo,
        SimpleSDMLayers,
        SimpleSDMDatasets,
        SimpleSDMPolygons,
        OccurrencesInterface,
        PseudoAbsences,
        Phylopic,
        GBIF,
        Fauxcurrences,
    ]
    mods = filter(in(_MOD_LIST), mods)

    seen_docs = Set{Any}()

    for mod in mods
        # Construct the binding relative to that module
        binding = Docs.Binding(mod, nameof(elem))
        meta = Docs.meta(mod)
        haskey(meta, binding) || continue

        multidoc = meta[binding]
        for sig in multidoc.order
            docstr = multidoc.docs[sig]

            # Avoid printing the exact same DocStr object twice
            docstr in seen_docs && continue
            push!(seen_docs, docstr)

            orig_md = Docs.parsedoc(docstr)

            # Shallow-copy only the outer MD wrappers so we don't mutate cached docs or deepcopy Modules
            md = Markdown.MD(copy(orig_md.content), orig_md.meta)
            parent = md
            while !isempty(parent.content) && parent.content[1] isa Markdown.MD
                child = parent.content[1]
                parent.content[1] = Markdown.MD(copy(child.content), child.meta)
                parent = parent.content[1]
            end

            # Extract and remove the signature block if present
            title = nothing
            if !isempty(parent.content) && parent.content[1] isa Markdown.Code
                sig_block = popfirst!(parent.content)
                title = sig_block.code
            end

            ast = parser(string(md))
            typst_output = typst(ast)

            if !isnothing(title)
                safe_title = replace(title, "\"" => "\\\"")
                cleaned_output = replace(typst_output, "```julia" => "```")
                println("""
#let target = sys.inputs.at("calepin-target", default: "paged")
#let docstring(title: [TITLE], body) = (
  [
    #if target == "html" [
      #html.elem("details", attrs: ("class": "docstring"))[
        #html.elem("summary")[#title]
        #html.elem("div", attrs: ("class": "docstring-text"))[#body]
      ]
    ] else [
      #strong(title)
      #quote(block: true)[
        #body
      ]
    ]
  ]
)
#docstring(title: [$(safe_title)])[
$(cleaned_output)]
""")
            end
        end
    end
end
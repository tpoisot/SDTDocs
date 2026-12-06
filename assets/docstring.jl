#| echo: false
#| results: "hidden"
#| eval: true

using CommonMark
import Markdown
using SpeciesDistributionToolkit
import Base.Docs

const components = Module[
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

parser = Parser()
enable!(parser, [TableRule(), MathRule(), FootnoteRule()])
function docstring(binding; allowed_modules=components)

    # Grab the methods for binding in its parent module and limit to the allowed
    # modules.
    mods = unique([parentmodule(binding); [m.module for m in methods(binding)]])
    if !isempty(allowed_modules)
        mods = filter(in(allowed_modules), mods)
    end

    seen_docs = Set{Any}()

    for mod in mods
        # Construct the binding relative to that module
        binding = Docs.Binding(mod, nameof(binding))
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

            # Get package info
            pkg_info = ""
            try
                # Try to get the first method's location
                method_list = methods(binding)
                if !isempty(method_list)
                    for method in method_list
                        if method.module in mods
                            pkg_info = string(method.module)
                            break
                        end
                    end
                end
            catch e
                # Silently fail if package info not available
            end

            if !isnothing(title)
                safe_title = replace(title, "\"" => "\\\"")
                cleaned_output = replace(typst_output, "```julia" => "```")

                # Build the metadata string for HTML - just the package name with icon
                metadata_html = ""
                if !isempty(pkg_info)
                    safe_pkg = replace(pkg_info, "\"" => "\\\"")
                    metadata_html = safe_pkg
                end

                # Build the function call with or without metadata
                metadata_arg = if !isempty(metadata_html)
                    ", metadata: [$(metadata_html)]"
                else
                    ""
                end

                println("""
#let target = sys.inputs.at("calepin-target", default: "paged")
#let docstring(title: [TITLE], body, metadata: none) = (
  [
    #if target == "html" [
      #html.elem("details", attrs: ("class": "docstring"))[
        #html.elem("summary")[#title]
        #html.elem("div", attrs: ("class": "docstring-text"))[#body]
        #if metadata != none [
          #html.elem("div", attrs: ("class": "docstring-meta"))[
            #html.elem("i", attrs: ("data-lucide": "package"))[]
            #metadata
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
#docstring(title: [$(safe_title)]$(if !isempty(metadata_html) ", metadata: [$(metadata_html)]" else "" end))[
$(cleaned_output)]
""")
            end
        end
    end
end
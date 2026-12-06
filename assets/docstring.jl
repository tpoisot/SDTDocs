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

const parser = let p = Parser()
    enable!(p, [TableRule(), MathRule(), FootnoteRule()])
    p
end

# Package to repo mapping
const package_repos = Dict(
    "SpeciesDistributionToolkit" => ("PoisotLab/SpeciesDistributionToolkit.jl", nothing),
    "SDeMo" => ("PoisotLab/SpeciesDistributionToolkit.jl", "SDeMo"),
    "SimpleSDMPolygons" => ("PoisotLab/SpeciesDistributionToolkit.jl", "SimpleSDMPolygons"),
    "SimpleSDMLayers" => ("PoisotLab/SpeciesDistributionToolkit.jl", "SimpleSDMLayers"),
    "SimpleSDMDatasets" => ("PoisotLab/SpeciesDistributionToolkit.jl", "SimpleSDMDatasets"),
    "OccurrencesInterface" => ("PoisotLab/SpeciesDistributionToolkit.jl", "OccurrencesInterface"),
    "PseudoAbsences" => ("PoisotLab/SpeciesDistributionToolkit.jl", "PseudoAbsences"),
    "Phylopic" => ("PoisotLab/SpeciesDistributionToolkit.jl", "Phylopic"),
    "GBIF" => ("PoisotLab/SpeciesDistributionToolkit.jl", "GBIF"),
    "Fauxcurrences" => ("PoisotLab/SpeciesDistributionToolkit.jl", "Fauxcurrences"),
)

"""
    path_to_github_url(file_path::String, line_number::Int, pkg_name::String) -> String

Convert a local Julia package path to a GitHub URL.
"""
function path_to_github_url(file_path::String, line_number::Int, pkg_name::String)
    # Get repo info
    if !haskey(package_repos, pkg_name)
        return file_path  # Return original if unknown package
    end

    repo_path, subdir = package_repos[pkg_name]

    # Extract the relative path from the file path
    # Format: /home/user/.julia/packages/PackageName/HASH/src/file.jl
    parts = split(file_path, "/")
    pkg_idx = findfirst(p -> p == "packages", parts)

    if isnothing(pkg_idx) || pkg_idx + 2 >= length(parts)
        return file_path
    end

    # Everything after the hash
    rel_parts = parts[(pkg_idx+3):end]

    # If this package is in a subdir, prepend it
    if !isnothing(subdir)
        rel_parts = [subdir; rel_parts]
    end

    rel_path = join(rel_parts, "/")

    return "https://github.com/$repo_path/blob/main/$rel_path#L$line_number"
end

"""
    get_bindings(name::Symbol; allowed_modules=components) -> Vector{Tuple{Module, Docs.Binding}}

Generate an array of bindings for a given name across all allowed modules.
Returns tuples of (module, binding) to track source correctly.
"""
function get_bindings(name::Symbol; allowed_modules=components)
    result = Tuple{Module,Docs.Binding}[]
    seen = Set{String}()

    for mod in allowed_modules
        binding = Docs.Binding(mod, name)
        meta = Docs.meta(mod)
        if haskey(meta, binding)
            key = "$(mod).$(name)"
            if key ∉ seen
                push!(seen, key)
                push!(result, (mod, binding))
            end
        end
    end

    return result
end

"""
    extract_binding_info(binding::Docs.Binding; from_module=nothing, allowed_modules=components) -> Vector{NamedTuple}

Extract information from all methods of a binding.
Gets prototype, package, source from method introspection.
Gets body from docstring if available.
"""
function extract_binding_info(binding::Docs.Binding; from_module=nothing, allowed_modules=components)
    target_mod = !isnothing(from_module) ? from_module : binding.mod
    name = binding.var

    obj = try
        getfield(target_mod, name)
    catch
        return NamedTuple[]
    end

    # Determine binding type
    binding_type = try
        if obj isa Function
            "function"
        elseif obj isa Type
            "type"
        elseif obj isa Module
            "module"
        else
            typeof(obj) |> string
        end
    catch
        "function"
    end

    # Get docstrings - try target_mod first, then search all allowed modules
    meta = Docs.meta(target_mod)
    correct_binding = Docs.Binding(target_mod, name)
    docstrings_dict = Dict()

    if haskey(meta, correct_binding)
        multidoc = meta[correct_binding]
        docstrings_dict = multidoc.docs
    else
        # If not found in target_mod, search all allowed modules
        for allowed_mod in allowed_modules
            try
                meta_candidate = Docs.meta(allowed_mod)
                correct_binding_candidate = Docs.Binding(allowed_mod, name)
                if haskey(meta_candidate, correct_binding_candidate)
                    multidoc = meta_candidate[correct_binding_candidate]
                    docstrings_dict = multidoc.docs
                    break
                end
            catch
            end
        end
    end

    results = NamedTuple[]

    # Get the base docstring for this binding (applies to all methods if no specific docs)
    base_body = ""
    if !isempty(docstrings_dict)
        # Try Union{} first (general docstring), then fall back to first available docstring
        docstr = if haskey(docstrings_dict, Union{})
            docstrings_dict[Union{}]
        else
            # Use first available docstring as the base
            first(values(docstrings_dict))
        end
        
        orig_md = Docs.parsedoc(docstr)
        md = Markdown.MD(copy(orig_md.content), orig_md.meta)
        parent = md
        while !isempty(parent.content) && parent.content[1] isa Markdown.MD
            child = parent.content[1]
            parent.content[1] = Markdown.MD(copy(child.content), child.meta)
            parent = parent.content[1]
        end

        # Remove the signature code block if present
        if !isempty(parent.content) && parent.content[1] isa Markdown.Code
            popfirst!(parent.content)
        end

        # Parse and format the docstring body
        ast = parser(string(md))
        base_body = typst(ast)
    end

    # Group methods by their source module to de-duplicate
    seen_modules = Set{Module}()
    method_count = 0
    for method in methods(obj)
        method_module = method.module
        
        # Only process one method per module to de-duplicate
        if method_module ∈ seen_modules
            continue
        end
        push!(seen_modules, method_module)
        method_count += 1

        # Extract just the signature part (before the @ symbol)
        full_str = string(method)
        prototype = split(full_str, " @ ")[1]

        package = string(method_module)
        source_path = path_to_github_url(string(method.file), Int64(method.line), package)

        # Try to get docstring body for this specific method, fall back to base docstring
        body = base_body
        sig_type = method.sig
        
        # First try in the target module's docstrings
        if haskey(docstrings_dict, sig_type)
            docstr = docstrings_dict[sig_type]
            orig_md = Docs.parsedoc(docstr)
            md = Markdown.MD(copy(orig_md.content), orig_md.meta)
            parent = md
            while !isempty(parent.content) && parent.content[1] isa Markdown.MD
                child = parent.content[1]
                parent.content[1] = Markdown.MD(copy(child.content), child.meta)
                parent = parent.content[1]
            end

            # Remove the signature code block if present
            if !isempty(parent.content) && parent.content[1] isa Markdown.Code
                popfirst!(parent.content)
            end

            # Parse and format the docstring body
            ast = parser(string(md))
            body = typst(ast)
        end

        push!(results, (; prototype, package, body, source_path, binding_type))
    end

    # If no methods were found (e.g., types with no constructors shown), create a single entry for the binding itself
    if method_count == 0
        prototype = string(name)
        package = string(target_mod)
        body = base_body

        # Try to find source info from the docstring metadata
        source_path = nothing
        if haskey(docstrings_dict, Union{})
            docstr = docstrings_dict[Union{}]
            if haskey(docstr.data, :path) && haskey(docstr.data, :linenumber)
                path = docstr.data[:path]
                line = docstr.data[:linenumber]
                source_path = path_to_github_url(string(path), Int64(line), string(target_mod))
            end
        end

        push!(results, (; prototype, package, body, source_path, binding_type))
    end

    return results
end

"""
    format_docstring_typst(info::NamedTuple) -> String

Format a docstring info object as a typst block with existing styling.
Passes metadata fields (type, package, source) to the typst function which handles rendering.
"""
function format_docstring_typst(info::NamedTuple)
    safe_title = replace(info.prototype, "\"" => "\\\"")
    cleaned_output = replace(info.body, "```julia" => "```")

    # Escape special characters in metadata
    safe_pkg = replace(info.package, "\"" => "\\\"")
    safe_source = if isnothing(info.source_path)
        ""
    else
        replace(string(info.source_path), "\"" => "\\\"")
    end

    # Build the metadata arguments
    binding_type_arg = if isnothing(info.binding_type)
        "binding-type: none"
    else
        "binding-type: [$(replace(info.binding_type, "\"" => "\\\""))]"
    end

    source_arg = if isempty(safe_source)
        ""
    else
        ", source: \"$(safe_source)\""
    end

    return """#docstring(title: [$(safe_title)], $(binding_type_arg), package: [$(safe_pkg)]$(source_arg))[$(cleaned_output)]"""
end

"""
    docstring(binding; allowed_modules=components)

Main function to process a binding and output formatted docstrings.
Maintains backward compatibility with the original interface.
"""
function docstring(binding; allowed_modules=components)
    # Convert binding to Symbol if needed
    name = if isa(binding, Symbol)
        binding
    else
        nameof(binding)
    end

    # Template definition as a string
    template = String(read(joinpath(dirname(Base.active_project()), "assets", "docstring-template.typ")))

    result_tuples = get_bindings(name; allowed_modules=allowed_modules)

    # Print template once at the start
    println(template)

    # Then print each docstring
    for (mod, doc_binding) in result_tuples
        infos = extract_binding_info(doc_binding; from_module=mod, allowed_modules=allowed_modules)
        for info in infos
            output = format_docstring_typst(info)
            println(template * "\n" * output)
        end
    end
end

#| echo: false
#| results: "hidden"
#| eval: true
#| script: false

using CommonMark
using Markdown

import Base.Docs

using SpeciesDistributionToolkit

const modules = (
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
)

const _MODULE_SET = Set{Module}(modules)

const _DocEntry = @NamedTuple{
    prototype::String,
    body::String,
    binding_type::String,
    exported::Bool,
    package::String,
    source_path::Union{Nothing, String},
    empty::Bool,
}

const parser = let p = Parser()
    enable!(p, [TableRule(), MathRule(), FootnoteRule()])
    p
end

"""
    _matches_doc_sig(arg_sig::Type, doc_sig::Type)

Check whether a method argument tuple type matches a documentation signature key, including `Union` signatures.
"""
function _matches_doc_sig(arg_sig::Type, doc_sig::Type)
    doc_sig === Union{} && return false
    if arg_sig == doc_sig || (arg_sig <: doc_sig && doc_sig <: arg_sig)
        return true
    end
    u_doc = Base.unwrap_unionall(doc_sig)
    if u_doc isa Union
        u_arg = Base.unwrap_unionall(arg_sig)
        n_args = length(u_arg.parameters)
        for member in Base.uniontypes(u_doc)
            rewrapped = Base.rewrap_unionall(member, doc_sig)
            if length(Base.unwrap_unionall(rewrapped).parameters) == n_args && arg_sig <: rewrapped
                return true
            end
        end
    end
    return false
end

"""
    _search_method_doc(mod::Module, m::Method, arg_sig::Type, include_type_doc::Bool)

Search the documentation metadata of `mod` for a docstring matching method `m` and `arg_sig`.
"""
function _search_method_doc(mod::Module, m::Method, arg_sig::Type, include_type_doc::Bool)
    meta = Docs.meta(mod)
    for (binding, multidoc) in meta
        binding.var === m.name || continue
        for (sig_key, docstr) in multidoc.docs
            if _matches_doc_sig(arg_sig, sig_key)
                return Docs.parsedoc(docstr)
            end
        end
        if include_type_doc && haskey(multidoc.docs, Union{})
            return Docs.parsedoc(multidoc.docs[Union{}])
        end
    end
    return nothing
end

"""
    _method_doc(m::Method; include_type_doc::Bool=false)

Return the parsed documentation for method `m`, or `nothing` if no matching docstring exists.
"""
function _method_doc(m::Method; include_type_doc::Bool = false)
    u = Base.unwrap_unionall(m.sig)
    arg_sig = Base.rewrap_unionall(Tuple{u.parameters[2:end]...}, m.sig)

    doc = _search_method_doc(m.module, m, arg_sig, include_type_doc)
    doc !== nothing && return doc

    for mod in modules
        mod === m.module && continue
        doc = _search_method_doc(mod, m, arg_sig, include_type_doc)
        doc !== nothing && return doc
    end

    return nothing
end

"""
    _search_binding_docstr(mod::Module, sym::Symbol)

Search the documentation metadata of `mod` for the `Union{}` binding docstring of `sym`.
"""
function _search_binding_docstr(mod::Module, sym::Symbol)
    meta = Docs.meta(mod)
    for (binding, multidoc) in meta
        binding.var === sym || continue
        if haskey(multidoc.docs, Union{})
            return multidoc.docs[Union{}]
        end
    end
    return nothing
end

"""
    _binding_docstr(def_mod::Module, sym::Symbol)

Return the raw `Docs.DocStr` for binding `sym`, searching `def_mod` first and then `modules`.
"""
function _binding_docstr(def_mod::Module, sym::Symbol)
    docstr = _search_binding_docstr(def_mod, sym)
    docstr !== nothing && return docstr

    for mod in modules
        mod === def_mod && continue
        docstr = _search_binding_docstr(mod, sym)
        docstr !== nothing && return docstr
    end

    return nothing
end

"""
    _type_kind(T::Type)

Return the kind label (`"abstract type"`, `"primitive type"`, `"struct"`, or `"type"`) for `T`.
"""
function _type_kind(T::Type)
    u = Base.unwrap_unionall(T)
    u isa DataType || return "type"
    isabstracttype(u) && return "abstract type"
    isprimitivetype(u) && return "primitive type"
    isstructtype(u) && return "struct"
    return "type"
end

"""
    _element_kind(m::Method)

Return the kind label (`"constructor"`, `"macro"`, `"function"`, `"callable object"`, or `"callable type"`) for method `m`.
"""
function _element_kind(m::Method)
    u = Base.unwrap_unionall(m.sig)
    p1 = u.parameters[1]

    if p1 isa DataType && p1.name === Type.body.name
        return "constructor"
    end

    if p1 isa DataType && isdefined(p1, :instance)
        inst = p1.instance
        if inst isa Function
            return startswith(string(m.name), '@') ? "macro" : "function"
        end
        return "callable object"
    end

    return "callable type"
end

"""
    _is_exported(mod::Module, sym::Symbol)

Return `true` if `sym` is exported by `mod`, its root module, or `SpeciesDistributionToolkit`.
"""
function _is_exported(mod::Module, sym::Symbol)
    Base.isexported(mod, sym) && return true
    root = Base.moduleroot(mod)
    (root !== mod && Base.isexported(root, sym)) && return true
    return Base.isexported(SpeciesDistributionToolkit, sym)
end

"""
    _format_binding_type(kind_str::AbstractString, exported::Bool)

Combine visibility and kind into a single label string.
"""
function _format_binding_type(kind_str::AbstractString, exported::Bool)
    return exported ? string("exported ", kind_str) : string("unexported ", kind_str)
end

"""
    _flatten_md!(blocks::Vector{Any}, x)

Recursively flatten nested `Markdown.MD` objects into `blocks`.
"""
function _flatten_md!(blocks::Vector{Any}, x)
    if x isa Markdown.MD
        for item in x.content
            _flatten_md!(blocks, item)
        end
    else
        push!(blocks, x)
    end
    return blocks
end

"""
    _extract_doc_parts(md::Markdown.MD)
    _extract_doc_parts(x)

Split a docstring into its leading signature line (or `nothing`) and body `Markdown.MD`.
"""
function _extract_doc_parts(md::Markdown.MD)
    blocks = _flatten_md!(Any[], md)
    isempty(blocks) && return (nothing, Markdown.MD())

    first_block = blocks[1]
    if first_block isa Markdown.Code
        lines = split(first_block.code, '\n'; keepempty = false)
        sig_title = isempty(lines) ? nothing : String(strip(first(lines)))

        if length(lines) > 1
            body_blocks = Any[Markdown.Code(first_block.language, join(lines[2:end], '\n'))]
            append!(body_blocks, @view blocks[2:end])
            return (sig_title, Markdown.MD(body_blocks))
        end
        return (sig_title, Markdown.MD(blocks[2:end]))
    end

    return (nothing, Markdown.MD(blocks))
end

_extract_doc_parts(x) = (nothing, Markdown.parse(string(x)))

"""
    _md_to_typst_body(md::Markdown.MD)

Convert a `Markdown.MD` body to a Typst string, returning `"empty docstring"` when empty.
"""
function _md_to_typst_body(md::Markdown.MD)
    isempty(md.content) && return "empty docstring"
    raw_md = Markdown.plain(md)
    # Prevent Calepin from rendering code blocks included after compilation
    raw_md = replace(
        raw_md,
        "```julia" => "```",
        "`` " => "` ",
        "`y." => "`y`.",
        "``` k``" => "`k`",
        "```k`" => "`k`",
    )
    ast = parser(raw_md)
    as_str = String(strip(CommonMark.typst(ast)))
    as_str = replace(
        as_str,
        " * " => " \\* ",
    )
    return as_str
end

"""
    _format_method_sig(m::Method)

Return the string signature of method `m` without its file location suffix.
"""
function _format_method_sig(m::Method)
    return replace(sprint(show, m), r"\s+@\s+.*$" => "")
end

"""
    _clean_prototype(prototype::AbstractString)

Normalize generated Julia symbol names, replace anonymous type parameters with letters, and escape underscores and `#` for Typst.
"""
function _clean_prototype(prototype::AbstractString)
    prototype = replace(prototype, r"var\"##([^\s]+)#\d+\"" => s"\1")
    prototype = replace(prototype, r"##([^\s]+)#\d+" => s"\1")
    prototype = replace(prototype, r"#([^\s]+)#\d+" => s"\1")
    prototype = replace(prototype, r"#+([^\s#]+)" => s"\1")
    prototype = replace(prototype, "@NamedTuple" => "\\@NamedTuple")
    prototype = replace(prototype, r" -> \d+" => "")
    prototype = replace(prototype, "var\"#ctor-self#\"" => "")

    seen = Dict{SubString{String}, Char}()
    next_char = 'A'
    for m in eachmatch(r"var\"#s\d+\"", prototype)
        if !haskey(seen, m.match)
            seen[m.match] = next_char
            next_char += 1
        end
    end
    if !isempty(seen)
        prototype = replace(prototype, seen...)
    end

    prototype = replace(prototype, "_" => "\\_")
    return replace(prototype, "#" => "\\#")
end

"""
    _entry_from_docstr(docstr, fallback_sig::AbstractString, kind_str::AbstractString, exported::Bool, pkg::AbstractString)

Build a `_DocEntry` from a raw `Docs.DocStr` or `nothing`.
"""
function _entry_from_docstr(
        docstr,
        fallback_sig::AbstractString,
        kind_str::AbstractString,
        exported::Bool,
        pkg::AbstractString,
    )::_DocEntry
    btype = _format_binding_type(kind_str, exported)
    if docstr === nothing
        return (
            prototype = _clean_prototype(fallback_sig),
            body = "empty docstring",
            binding_type = btype,
            exported = exported,
            package = String(pkg),
            source_path = nothing,
            empty = true,
        )
    end

    path = get(docstr.data, :path, nothing)
    line = get(docstr.data, :linenumber, 0)
    src = path === nothing ? nothing : string(path, ':', line)

    parsed = Docs.parsedoc(docstr)
    sig_from_doc, body_md = _extract_doc_parts(parsed)
    title = (sig_from_doc === nothing || isempty(sig_from_doc)) ? fallback_sig : sig_from_doc
    body = _md_to_typst_body(body_md)


    return (
        prototype = _clean_prototype(title),
        body = body,
        binding_type = btype,
        exported = exported,
        package = String(pkg),
        source_path = src,
        empty = (body == "empty docstring"),
    )
end

"""
    doc_info(m::Method; include_type_doc::Bool=false)
    doc_info(ms::Union{Base.MethodList,AbstractVector{Method}}; include_type_doc::Bool=false)
    doc_info(f::Function; include_type_doc::Bool=false, only_toolkit::Bool=true)
    doc_info(T::Type; only_toolkit::Bool=true)
    doc_info(M::Module; exported_only::Bool=false)
    doc_info(sym::Symbol; exported_only::Bool=false)
    doc_info(name::AbstractString; exported_only::Bool=false)

Extract structured docstring metadata entries for a method, method collection, function, type, module, symbol, or name string.
"""
function doc_info(m::Method; include_type_doc::Bool = false)::_DocEntry
    doc = _method_doc(m; include_type_doc = include_type_doc)
    pkg = string(nameof(Base.moduleroot(m.module)))
    src = string(m.file, ':', m.line)
    fallback_sig = _format_method_sig(m)
    exported = _is_exported(m.module, m.name)
    btype = _format_binding_type(_element_kind(m), exported)

    sig_from_doc, body_md = doc === nothing ? (nothing, Markdown.MD()) : _extract_doc_parts(doc)
    title = (sig_from_doc === nothing || isempty(sig_from_doc)) ? fallback_sig : sig_from_doc
    body = _md_to_typst_body(body_md)

    return (
        prototype = _clean_prototype(title),
        body = body,
        binding_type = btype,
        exported = exported,
        package = pkg,
        source_path = src,
        empty = (doc === nothing),
    )
end

function doc_info(ms::Union{Base.MethodList, AbstractVector{Method}}; include_type_doc::Bool = false)::Vector{_DocEntry}
    return _DocEntry[doc_info(m; include_type_doc = include_type_doc) for m in ms]
end

function doc_info(f::Function; include_type_doc::Bool = false, only_toolkit::Bool = true)::Vector{_DocEntry}
    entries = _DocEntry[]
    for m in methods(f)
        if !only_toolkit || Base.moduleroot(m.module) in _MODULE_SET
            push!(entries, doc_info(m; include_type_doc = include_type_doc))
        end
    end
    return entries
end

function doc_info(T::Type; only_toolkit::Bool = true)::Vector{_DocEntry}
    u = Base.unwrap_unionall(T)
    def_mod = u isa DataType ? parentmodule(u) : Main
    tname = u isa DataType ? nameof(u) : Symbol(T)
    pkg = string(nameof(Base.moduleroot(def_mod)))

    docstr = _binding_docstr(def_mod, tname)
    entries = _DocEntry[
        _entry_from_docstr(
            docstr,
            string(T),
            _type_kind(T),
            _is_exported(def_mod, tname),
            pkg,
        ),
    ]

    for m in methods(T)
        if !only_toolkit || Base.moduleroot(m.module) in _MODULE_SET
            push!(entries, doc_info(m; include_type_doc = false))
        end
    end

    return entries
end

function doc_info(M::Module; exported_only::Bool = false)::Vector{_DocEntry}
    pkg = string(nameof(Base.moduleroot(M)))
    mod_docstr = _binding_docstr(M, nameof(M))
    entries = _DocEntry[
        _entry_from_docstr(
            mod_docstr,
            string(M),
            "module",
            _is_exported(parentmodule(M), nameof(M)),
            pkg,
        ),
    ]
    seen_objects = IdDict{Any, Bool}()

    for sym in names(M; all = (!exported_only), imported = false)
        sym === nameof(M) && continue
        startswith(string(sym), '#') && continue
        isdefined(M, sym) || continue

        val = getfield(M, sym)
        haskey(seen_objects, val) && continue
        seen_objects[val] = true

        if val isa Module && val !== M
            push!(
                entries,
                _entry_from_docstr(
                    _binding_docstr(val, nameof(val)),
                    string(val),
                    "module",
                    _is_exported(M, sym),
                    pkg,
                ),
            )
        elseif val isa Type
            append!(entries, doc_info(val; only_toolkit = true))
        elseif val isa Function
            append!(entries, doc_info(val; only_toolkit = true))
        else
            docstr = _binding_docstr(M, sym)
            if docstr !== nothing
                push!(
                    entries,
                    _entry_from_docstr(
                        docstr,
                        string(sym),
                        "constant",
                        _is_exported(M, sym),
                        pkg,
                    ),
                )
            end
        end
    end

    return entries
end

function doc_info(sym::Symbol; exported_only::Bool = false)::Vector{_DocEntry}
    entries = _DocEntry[]
    seen_objects = IdDict{Any, Bool}()

    for M in modules
        isdefined(M, sym) || continue
        exported_only && !_is_exported(M, sym) && continue

        val = getfield(M, sym)
        haskey(seen_objects, val) && continue
        seen_objects[val] = true

        if val isa Module
            append!(entries, doc_info(val; exported_only = exported_only))
        elseif val isa Type
            append!(entries, doc_info(val; only_toolkit = true))
        elseif val isa Function
            append!(entries, doc_info(val; only_toolkit = true))
        else
            docstr = _binding_docstr(M, sym)
            push!(
                entries,
                _entry_from_docstr(
                    docstr,
                    string(sym),
                    "constant",
                    _is_exported(M, sym),
                    string(nameof(Base.moduleroot(M))),
                ),
            )
        end
    end

    return entries
end

function doc_info(name::AbstractString; exported_only::Bool = false)::Vector{_DocEntry}
    clean = strip(name)
    sym = startswith(clean, '@') ? Symbol(clean) : Symbol(last(split(clean, '.')))
    return doc_info(sym; exported_only = exported_only)
end

"""
    _sanitize_source(infos::_DocEntry)

Convert a local source path in `infos` to a GitHub URL for `SpeciesDistributionToolkit.jl`.
"""
function _sanitize_source(infos::_DocEntry)
    root = "https://github.com/PoisotLab/SpeciesDistributionToolkit.jl/blob/main/"
    if infos.package != "SpeciesDistributionToolkit"
        root *= string(infos.package, '/')
    end
    root *= "src/"
    _, stem = split(infos.source_path, Regex("/$(infos.package)/\\w+/src/"))
    stem, line_number = split(stem, ':')
    return string(root, stem, "#L", line_number)
end

"""
    _format_docstring_typst(info::_DocEntry)
    _format_docstring_typst(infos::Union{AbstractVector{_DocEntry},Tuple})

Render one or more `_DocEntry` items as Typst `#docstring(...)` calls.
"""
function _format_docstring_typst(info::_DocEntry)
    safe_title = replace(info.prototype, "\"" => "\\\"")
    safe_pkg = replace(info.package, "\"" => "\\\"")
    safe_source = isnothing(info.source_path) ? "" : replace(_sanitize_source(info), "\"" => "\\\"")

    kind_val = if hasproperty(info, :kind) && !isnothing(info.kind)
        string(info.kind)
    elseif !isnothing(info.binding_type)
        replace(string(info.binding_type), r"^(exported|unexported)\s+" => "")
    else
        nothing
    end

    kind_arg = isnothing(kind_val) ? "kind: none" : "kind: \"$(replace(kind_val, "\"" => "\\\""))\""
    empty_arg = info.empty ? "empty: true" : "empty: false"
    exported_arg = "exported: $(info.exported)"
    source_arg = isempty(safe_source) ? "" : ", source: \"$(safe_source)\""

    return "#docstring(title: [$(safe_title)], $(kind_arg), $(exported_arg), $(empty_arg), package: [$(safe_pkg)]$(source_arg))[$(info.body)]"
end

function _format_docstring_typst(infos::Union{AbstractVector{_DocEntry}, Tuple})
    template_path = joinpath(dirname(Base.active_project()), "assets", "docstring-template.typ")
    template = read(template_path, String)
    sorted_infos = sort(collect(infos); by = x -> x.empty)
    io = IOBuffer()
    write(io, template, '\n')
    for (i, info) in enumerate(sorted_infos)
        i > 1 && write(io, "\n\n")
        write(io, _format_docstring_typst(info))
    end
    return String(take!(io))
end

"""
    docstring(target; level::Int=2, kwargs...)

Print the Typst-formatted docstring section for `target`.
"""
function docstring(target; level::Int = 2, kwargs...)
    io = IOBuffer()
    write(io, '\n')
    if level > 0
        cln = _clean_prototype(string(target))
        write(io, '='^level, ' ', cln, "\n\n")
    end
    write(io, _format_docstring_typst(doc_info(target; kwargs...)))
    println(String(take!(io)))
    return nothing
end

"""
    pkgdoc(n; level::Int=2)

Print Typst-formatted docstring sections for all non-empty entries in collection `n`.
"""
function pkgdoc(n; level::Int = 2)
    cleaned = Dict{String, Vector{_DocEntry}}()
    for p in n
        c = _clean_prototype(string(p))
        d = filter(i -> !i.empty, doc_info(p))
        if !isempty(d)
            if haskey(cleaned, c)
                append!(cleaned[c], d)
            else
                cleaned[c] = d
            end
        end
    end

    io = IOBuffer()
    write(io, "#import \"/assets/docstring-template.typ\": docstring\n")
    for k in sort!(collect(keys(cleaned)))
        write(io, "\n\n")
        if level > 0
            write(io, '='^level, ' ', k, '\n')
        end
        for (i, info) in enumerate(cleaned[k])
            write(io, i == 1 ? "\n" : "\n\n")
            write(io, _format_docstring_typst(info))
        end
    end
    println(String(take!(io)))
    return nothing
end

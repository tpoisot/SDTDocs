#| echo: false
#| results: "hidden"
#| eval: true
#| script: false

using CommonMark
using REPL
using Markdown

import Base.Docs

using SpeciesDistributionToolkit
const modules = Module[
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

function matches_doc_sig(arg_sig::Type, doc_sig::Type)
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

function method_doc(m::Method; include_type_doc::Bool=false)
    u = Base.unwrap_unionall(m.sig)
    arg_sig = Base.rewrap_unionall(Tuple{u.parameters[2:end]...}, m.sig)

    for mod in unique([m.module, modules...])
        meta = Docs.meta(mod)
        for (binding, multidoc) in meta
            binding.var === m.name || continue
            for (sig_key, docstr) in multidoc.docs
                if matches_doc_sig(arg_sig, sig_key)
                    return Docs.parsedoc(docstr)
                end
            end
            if include_type_doc && haskey(multidoc.docs, Union{})
                return Docs.parsedoc(multidoc.docs[Union{}])
            end
        end
    end

    return nothing
end

function _binding_docstr(def_mod::Module, sym::Symbol)
    for mod in unique([def_mod, modules...])
        meta = Docs.meta(mod)
        for (binding, multidoc) in meta
            binding.var === sym || continue
            if haskey(multidoc.docs, Union{})
                return multidoc.docs[Union{}]
            end
        end
    end
    return nothing
end

function _type_kind(T::Type)
    u = Base.unwrap_unionall(T)
    u isa DataType || return "type"
    isabstracttype(u) && return "abstract type"
    isprimitivetype(u) && return "primitive type"
    isstructtype(u) && return "struct"
    return "type"
end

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

function _is_exported(mod::Module, sym::Symbol)
    mods_to_check = unique([mod, Base.moduleroot(mod), SpeciesDistributionToolkit])
    return any(m -> Base.isexported(m, sym), mods_to_check)
end

function _format_binding_type(kind_str::String, exported::Bool)
    vis = exported ? "exported" : "unexported"
    return "$(vis) $(kind_str)"
end

function _extract_doc_parts(md::Markdown.MD)
    blocks = Any[]
    function flatten!(x)
        if x isa Markdown.MD
            foreach(flatten!, x.content)
        else
            push!(blocks, x)
        end
    end
    flatten!(md)

    isempty(blocks) && return (nothing, Markdown.MD())

    if blocks[1] isa Markdown.Code
        lines = split(blocks[1].code, '\n'; keepempty=false)
        sig_title = isempty(lines) ? nothing : strip(first(lines))

        rest_code = length(lines) > 1 ? [Markdown.Code(blocks[1].language, join(lines[2:end], '\n'))] : Any[]
        body_md = Markdown.MD(vcat(rest_code, blocks[2:end]))
        return (sig_title, body_md)
    else
        return (nothing, Markdown.MD(blocks))
    end
end

_extract_doc_parts(x) = (nothing, Markdown.parse(string(x)))

function _md_to_typst_body(md::Markdown.MD)
    isempty(md.content) && return "empty docstring"
    raw_md = Markdown.plain(md)
    # This line is important so that Calepin does not attempt to render something that is included _after_ the compilation
    raw_md = replace(raw_md, "```julia" => "```")
    # This is because some docstrings are fucked up and will need to be fixed eventually
    raw_md = replace(raw_md, "`` " => "` ")
    raw_md = replace(raw_md, "`y." => "`y`.")
    raw_md = replace(raw_md, "``` k``" => "`k`")
    raw_md = replace(raw_md, "```k`" => "`k`")
    ast = parser(raw_md)
    return strip(CommonMark.typst(ast))
end

function format_method_sig(m::Method)
    return sprint(show, m) |> s -> replace(s, r"\s+@\s+.*$" => "")
end

function _clean_prototype(prototype::AbstractString)
    # We need to check whether the prototype contains `var"##fname#dd"`
    prototype = replace(prototype, r"var\"##([^\s]+)#\d+\"" => s"\1")
    prototype = replace(prototype, r"##([^\s]+)#\d+" => s"\1")
    prototype = replace(prototype, r"#([^\s]+)#\d+" => s"\1")
    prototype = replace(prototype, r"#([^\s]+)" => s"\1")
    prototype = replace(prototype, r" -> \d+" => s"")
    # We need to check whether the prototype contains `var"#ctor-self#"`
    prototype = replace(prototype, "var\"#ctor-self#\"" => "")
    # We need to check whether the prototype contains `var"#\d\d"`
    matches = findall(r"var\"\#s\d+\"", prototype)
    if !isempty(matches)
        letters = reduce(*, collect('A':'Z'))
        temp_types = unique([prototype[match] for match in matches])
        for (i, r) in enumerate(temp_types)
            prototype = replace(prototype, r => letters[i])
        end
    end
    # We espace the underscores
    prototype = replace(prototype, "_" => "\\_")
    # We return here
    return prototype
end

function _entry_from_docstr(docstr, fallback_sig::String, kind_str::String, exported::Bool, pkg::String)
    btype = _format_binding_type(kind_str, exported)
    if docstr === nothing
        return (
            prototype=_clean_prototype(fallback_sig),
            body="empty docstring",
            binding_type=btype,
            exported=exported,
            package=pkg,
            source_path=nothing,
            empty=true
        )
    end
    path = get(docstr.data, :path, nothing)
    line = get(docstr.data, :linenumber, 0)
    src = path === nothing ? nothing : "$(path):$(line)"

    parsed = Docs.parsedoc(docstr)
    sig_from_doc, body_md = _extract_doc_parts(parsed)
    title = (sig_from_doc === nothing || isempty(sig_from_doc)) ? fallback_sig : sig_from_doc

    return (
        prototype=_clean_prototype(title),
        body=_md_to_typst_body(body_md),
        binding_type=btype,
        exported=exported,
        package=pkg,
        source_path=src,
        empty=_md_to_typst_body(body_md) == "empty docstring"
    )
end

function doc_info(m::Method; include_type_doc::Bool=false)
    doc = method_doc(m; include_type_doc=include_type_doc)
    pkg = string(nameof(Base.moduleroot(m.module)))
    src = "$(m.file):$(m.line)"
    fallback_sig = format_method_sig(m)
    exported = _is_exported(m.module, m.name)
    btype = _format_binding_type(_element_kind(m), exported)

    sig_from_doc, body_md = doc === nothing ? (nothing, Markdown.MD()) : _extract_doc_parts(doc)
    title = (sig_from_doc === nothing || isempty(sig_from_doc)) ? fallback_sig : sig_from_doc

    empty = doc === nothing

    return (
        prototype=_clean_prototype(title),
        body=_md_to_typst_body(body_md),
        binding_type=btype,
        exported=exported,
        package=pkg,
        source_path=src,
        empty=empty
    )
end

function doc_info(ms::Union{Base.MethodList,AbstractVector{Method}}; include_type_doc::Bool=false)
    return Tuple(doc_info(m; include_type_doc=include_type_doc) for m in ms)
end

function doc_info(f::Function; include_type_doc::Bool=false, only_toolkit::Bool=true)
    ms = collect(methods(f))
    if only_toolkit
        filter!(m -> Base.moduleroot(m.module) in modules, ms)
    end
    return doc_info(ms; include_type_doc=include_type_doc)
end

function doc_info(T::Type; only_toolkit::Bool=true)
    u = Base.unwrap_unionall(T)
    def_mod = u isa DataType ? parentmodule(u) : Main
    tname = u isa DataType ? nameof(u) : Symbol(T)
    pkg = string(nameof(Base.moduleroot(def_mod)))

    docstr = _binding_docstr(def_mod, tname)
    type_entry = _entry_from_docstr(
        docstr,
        string(T),
        _type_kind(T),
        _is_exported(def_mod, tname),
        pkg,
    )

    ms = collect(methods(T))
    if only_toolkit
        filter!(m -> Base.moduleroot(m.module) in modules, ms)
    end
    constructor_entries = doc_info(ms; include_type_doc=false)

    return (type_entry, constructor_entries...)
end

function doc_info(M::Module; exported_only::Bool=false)
    pkg = string(nameof(Base.moduleroot(M)))
    mod_docstr = _binding_docstr(M, nameof(M))
    mod_entry = _entry_from_docstr(
        mod_docstr,
        string(M),
        "module",
        _is_exported(parentmodule(M), nameof(M)),
        pkg,
    )

    entries = Any[mod_entry]
    seen_objects = IdDict{Any,Bool}()

    for sym in names(M; all=(!exported_only), imported=false)
        sym === nameof(M) && continue
        startswith(string(sym), '#') && continue
        isdefined(M, sym) || continue

        val = getfield(M, sym)
        haskey(seen_objects, val) && continue
        seen_objects[val] = true

        if val isa Module && val !== M
            push!(entries, _entry_from_docstr(
                _binding_docstr(val, nameof(val)),
                string(val),
                "module",
                _is_exported(M, sym),
                pkg,
            ))
        elseif val isa Type
            append!(entries, doc_info(val; only_toolkit=true))
        elseif val isa Function
            append!(entries, doc_info(val; only_toolkit=true))
        else
            docstr = _binding_docstr(M, sym)
            if docstr !== nothing
                push!(entries, _entry_from_docstr(
                    docstr,
                    string(sym),
                    "constant",
                    _is_exported(M, sym),
                    pkg,
                ))
            end
        end
    end

    return Tuple(entries)
end

function doc_info(sym::Symbol; exported_only::Bool=false)
    entries = Any[]
    seen_objects = IdDict{Any,Bool}()

    for M in modules
        isdefined(M, sym) || continue
        exported_only && !_is_exported(M, sym) && continue

        val = getfield(M, sym)
        haskey(seen_objects, val) && continue
        seen_objects[val] = true

        if val isa Module
            append!(entries, doc_info(val; exported_only=exported_only))
        elseif val isa Type
            append!(entries, doc_info(val; only_toolkit=true))
        elseif val isa Function
            append!(entries, doc_info(val; only_toolkit=true))
        else
            docstr = _binding_docstr(M, sym)
            push!(entries, _entry_from_docstr(
                docstr,
                string(sym),
                "constant",
                _is_exported(M, sym),
                string(nameof(Base.moduleroot(M))),
            ))
        end
    end

    return Tuple(entries)
end

function doc_info(name::AbstractString; exported_only::Bool=false)
    clean = strip(name)
    sym = startswith(clean, '@') ? Symbol(clean) : Symbol(last(split(clean, '.')))
    return doc_info(sym; exported_only=exported_only)
end

function sanitize_source(infos)
    root = "https://github.com/PoisotLab/SpeciesDistributionToolkit.jl/blob/main/"
    if infos.package != "SpeciesDistributionToolkit"
        root *= "$(infos.package)/"
    end
    root *= "src/"
    _, stem = split(infos.source_path, Regex("/$(infos.package)/\\w+/src/"))
    stem, line_number = split(stem, ':')
    root *= "$(stem)#L$(line_number)"
    return root
end

function format_docstring_typst(info::NamedTuple)
    safe_title = replace(info.prototype, "\"" => "\\\"")
    cleaned_output = info.body

    safe_pkg = replace(info.package, "\"" => "\\\"")
    safe_source = if isnothing(info.source_path)
        ""
    else
        url = sanitize_source(info)
        replace(url, "\"" => "\\\"")
    end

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

    return "#docstring(title: [$(safe_title)], $(kind_arg), $(exported_arg), $(empty_arg), package: [$(safe_pkg)]$(source_arg))[$(cleaned_output)]"
end

function format_docstring_typst(infos::Tuple)
    template = String(read(joinpath(dirname(Base.active_project()), "assets", "docstring-template.typ")))
    infos = sort([infos...], by=(x) -> x.empty)
    docstrings = (format_docstring_typst(i) for i in infos)
    return (template * "\n" * join(docstrings, "\n\n"))
end

function docstring(target; level=2, kwargs...)
    template = "\n"
    if level > 0
        cln = _clean_prototype(string(target))
        template *= "="^level * " $(cln)\n\n"
    end
    template *= format_docstring_typst(doc_info(target; kwargs...))
    println(template)
end

function pkgdoc(n; level=2)
    # Step 1 - we generate a dict with cleaned names only
    cleaned = Dict{String,Tuple}()
    for p in n
        c = _clean_prototype(string(p))
        d = doc_info(p)
        d = filter(i -> (!i.empty), d)
        if !isempty(d)
            d = tuple(d...)
            if haskey(cleaned, c)
                cleaned[c] = (cleaned[c]..., d...)
            else
                cleaned[c] = d
            end
        end
    end
    # Step 2 - we go through the list of keys and we print the docstrings
    template = "#import \"/assets/docstring-template.typ\": docstring\n"
    for k in sort(collect(keys(cleaned)))
        v = cleaned[k]
        template *= "\n\n"
        if level > 0
            template *= "="^level * " $(k)\n"
        end
        docstrings = format_docstring_typst.(v)
        template = template * "\n" * join(docstrings, "\n\n")
    end
    # Now we print?
    println(template)
end

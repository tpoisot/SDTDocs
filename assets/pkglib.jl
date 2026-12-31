#| echo: false
#| results: "hidden"
#| eval: true
#| script: false

"""
    _is_valid_binding(namespace::Module, name::Symbol)

Return `true` if `name` is a defined, non-module, non-compiler-generated binding in `namespace`.
"""
function _is_valid_binding(namespace::Module, name::Symbol)
    s = string(name)
    return isdefined(namespace, name) &&
        !(getfield(namespace, name) isa Module) &&
        (name !== nameof(namespace)) &&
        !(name in (:include, :eval, :meta)) &&
        !startswith(s, '#')
end

"""
    pkglib(namespace::Module)

Print Typst-formatted API documentation grouped into public interface, private interface, and package internals for `namespace`.
"""
function pkglib(namespace::Module)
    all_names = filter(name -> _is_valid_binding(namespace, name), names(namespace; all = true))
    public_interface = filter(name -> _is_valid_binding(namespace, name), names(namespace; all = false))

    unexported = setdiff(all_names, public_interface)
    internals = filter(n -> startswith(string(n), '_'), unexported)
    private_interface = filter(n -> !startswith(string(n), '_'), unexported)

    println(
        """

        The *Public interface* is functions you can use directly in the analysis,
        which are re-exported by `SpeciesDistributionToolkit`. The *Private
        interface* is all functions that are not exported, and must be prefixed by
        the name of the package where they are declared. The *Package internals* are
        usually not something that comes up during an analysis, and are intended to
        be used for development of further package functionalities.

        """
    )

    println("\n= Public interface\n")
    pkgdoc(sort!(public_interface))

    println("\n= Private interface\n")
    pkgdoc(sort!(private_interface))

    println("\n= Package internals\n")
    pkgdoc(sort!(internals))

    return nothing
end

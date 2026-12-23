#| echo: false
#| results: "hidden"
#| eval: true
#| script: false

function pkglib(namespace::Module)
    # List ALL the names
    all_names = filter(names(namespace, all=true)) do name
        isdefined(namespace, name) &&
        !(getfield(namespace, name) isa Module) &&
        (name != Symbol(namespace)) &&
        !(name in (:include, :eval, :meta))
    end

    # List only the exported names
    public_interface = filter(names(namespace, all=false)) do name
        isdefined(namespace, name) &&
        !(getfield(namespace, name) isa Module) &&
        (name != Symbol(namespace)) &&
        !(name in (:include, :eval, :meta))
    end

    # Split the internals which start by _ (by convention)
    unexported = setdiff(all_names, public_interface)
    internals = filter(n-> startswith("_")(string(n)), unexported)
    private_interface = filter(n-> !startswith("_")(string(n)), unexported)

    println("\nThe *Public interface* is functions you can use directly in the analysis, which are re-exported by `SpeciesDistributionToolkit`. The *Private interface* is all functions that are not exported, and must be prefixed by the name of the package where they are declared. The *Package internals* are usually not something that comes up during an analysis, and are intended to be used for development of further package functionalities.\n")

    println("\n= Public interface\n")
    pkgdoc(sort(public_interface))

    println("\n= Private interface\n")
    pkgdoc(sort(private_interface))

    println("\n= Package internals\n")
    pkgdoc(sort(internals))

    return nothing
end

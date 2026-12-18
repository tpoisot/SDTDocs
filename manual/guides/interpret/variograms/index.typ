#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Variograms])
#show: usecase.with(related: ("SpeciesDistributionToolkit.variogram", "SpeciesDistributionToolkit.fitvariogram",))

The package has limited functionalities to generate and fit empirical variograms. These are intended as companion functions to the tessellation feature, in order to approximate a relevant size for the tiling, but can also be used to measure some core spatial properties of objects with coordinates.

#calepin.elements.callout(kind: "warning", title: [Unstable API])[
  The functions on this page should be considered a work in progress, and their behavior is likely to change in ways that will be documented here. These should be treated primarily as convenience functions.
]

Broadly speaking, any object that has spatial information can be used with the `variogram` function. With layers, similarity is based on the layer value. For `SDM` (and other model types), similarity is based on presence/absence of georeferenced instances. This is similar to `AbstractOccurrenceCollection`, which is actually what powers the variogram for SDMs internally. To simplify this page, we will limit our discussion to layers.

```julia
polygon = getpolygon(PolygonData(OpenStreetMap, Places); place = "Corsica")
temperature = SDMLayer(RasterData(CHELSA2, AverageTemperature), polygon)
mask!(temperature, polygon);
```

Variograms are estimated using an isotropic empirical semi-variogram approach, and so we need to specific the bin width (in kilometers), and the shift between bins (in klometers as well). The variogram function will guesstimate the number of point pairs to measure in order to ensure that the average coverage of each bin is around 30 samples.

= Raw data for the variogram

The `variogram` function returns three vectors: the center of the bins, the dissimilarity (variance) within the bin, and the number of samples within the bin.

```julia
x, y, n = SDT.variogram(temperature; width = 2.0, shift = 0.5);
```

This is the core information we use to fit the variogram, and it is a good idea to inspect these results in order to see what good starting values for the nugget, range, and sill could be.

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1, 1]; xlabel = "Distance", ylabel = "Variogram")
scatter!(ax, x, y; markersize = n ./ maximum(n) .* 8 .+ 4, color = :grey50)
bracket!(ax, 10., 5., 50., 5., text="Range", style=:square, orientation=:down)
bracket!(ax, 5., 0., 5., 2.5, text="Nugget", style=:square, orientation=:down)
bracket!(ax, 12., 6., 12., 10., text="Sill", style=:square, orientation=:up)
ylims!(ax, 0.0, 1.1*maximum(y))
xlims!(ax; low = 0.0)
current_figure()
```

Note that the values end up being very correlated at extremely high distances, which makes sense: the climate is similar everywhere on the coasts, and some of the furthest points (in space) are therefore the most similar.

= Fitting the variogram

The `fitvariogram` method will get the parameters for one of the usual variogram models (there are other models, see the documentation for this function):

```julia
families = [:gaussian, :spherical, :exponential, :cubic, :stable, :cauchy, :gamma]
```

In order to ensure that the parameters make sense, we will look at the previously generated figure and come up with an estimated range for the parameters. These parameters correspond to the annotated rangebars on the previous figure.

```julia
params = (;
  sill = (6.0, 10.0),
  nugget = (0.0, 2.5),
  range = (10.0, 50.0),
  parameter = (0.05, 2.5),
)
```

The parameter is not used by all methods, but is required to be estimated for `:gamma`, `:cauchy`, and `:stable`. Note that `:hyperbolic` is a specific case of `:gamma` with the parameter set to 1. If you do not want to set some parameters, the `fitvariogram` method will take some educated guesses.

We will collect all these models in a dictionary. To gain time, this is multi-threaded:

```julia
fits = map(families) do family
    Threads.@spawn begin
        return family => SDT.fitvariogram(x, y, n; family = family, params...)
    end
end
M = fetch.(fits)
D = Dict(M);
```

This function relies on the Nelder-Mead solver to find an approximate value of the parameters. Note that the error associated to each parameter set accounts for the number of samples in each bin, and that samples get linearly less weight with decreasing number of observations.

The outputs are named tuples with fields for the nugget, sill, range, as well as the error, and a function giving the best model.

```julia
#| fig-device-format: "png"
f = Figure()
ax = Axis(f[1, 1]; xlabel = "Distance", ylabel = "Variogram")
scatter!(ax, x, y; markersize = n ./ maximum(n) .* 8 .+ 4, color = :grey50)
vx = LinRange(0.0, 0.7 * maximum(x), 100)
for (fam, mod) in D
    lines!(ax, vx, mod.model.(vx); label = string(fam))
end
ylims!(ax, 0.0, 1.1*maximum(y))
xlims!(ax; low = 0.0)
axislegend(ax; position = :rb, nbanks = 3)
current_figure()
```

We can aggregate this information to figure out which model describes the data better:

```julia
#| results: "typst"
import PrettyTables
M = permutedims(
    hcat([[fam, mod.range, mod.nugget, mod.sill, mod.error] for (fam, mod) in D]...),
)
rnk = sortperm(M[:, 5])
M = M[rnk, :];
PrettyTables.pretty_table(
    M;
    alignment = [:l, :c, :c, :c, :c],
    backend = :typst,
    column_labels = ["Model", "Range", "Nugget", "Sill", "RMSE"],
)
```
#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Defining a new transformer])
#show: usecase.with(
  related: ("Transformer",),
)

A classifier is a `struct` that is mutable and a subtype of `Transformer`. It _must_ overload two methods: `SDeMo.train!` and `StatsAPI.predict`.

We can, for example, define an hypothetical transformer that would take the log of a feature, if the ratio between the min and max is more than 100, and all values in the feature are positive.

```julia
#| eval: false
"""
  LogTransform

A transformer that turns a feature into its log if the ratio between the min and max is more than 100, and the feature values are all positive.
"""
Base.@kwdef mutable struct LogTransform <: Transformer
  apply::Vector{Bool} = Bool[]
end
```

= Training method

The training method takes  the transformer first, then a training feature matrix, and then optionnal keyword arguments.

```julia
#| eval: false
function SDeMo.train!(tr::LogTransform, X)
  m = minimum(X; dims=2)
  M = maximum(X; dims=2)
  tr.apply = vec((m .> 0.0) .& (M ./ (m .+ eps()) .> 100.))
  return tr
end
```

= Prediction method

The prediction method is called before passing the data to the classifier. In our case, this would be (minus any attempt at optimization):

```julia
#| eval: false
function StatsAPI.predict(tr::LogTransform, x::AbstractVector)
  return [(tr.apply[i] ? log : identity)(x[i]) for i in eachindex(tr.apply)]
end
function StatsAPI.predict(tr::LogTransform, X::AbstractMatrix)
  f = [tr.apply[i] ? log : identity for i in eachindex(tr.apply)]
  return reduce(vcat, f[i].(X[i:i, :]) for i in eachindex(f))
end
```

Note that we are overloading `StatsAPI.predict`, which avoids namespace issues.

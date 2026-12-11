#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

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

A transformer that turns a feature into its log if the ratio
between the min and max is more than a threshold, with default
value of 100., and the feature values are all positive.
"""
Base.@kwdef mutable struct LogTransform <: Transformer
  threshold::Float = 100.0
  apply::Vector{Bool} = Bool[]
end
```

We want this transformer to have an hyper-parameter, which is the threshold above which the transformation is applied:

```julia
#| eval: false
hyperparameters(::Type{LogTransform}) = (:threshold,)
```

We can then set the value of the hyper-parameter directly:

```julia
#| eval: false
lt = LogTransform()
hyperparameter!(lt, :threshold, 10.)
```

Or we can set the hyper-parameter once the transformer has been used in a model:

```julia
#| eval: false
model = SDM(LogTransform, Logistic, SDeMo.__demodata()...)
hyperparameter!(transformer(model), :threshold, 10.)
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

#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Defining a new transformer])
#show: usecase.with(
  related: ("Transformer",),
)

A classifier is a `struct` that is mutable and a subtype of `Transformer`. It _must_ overload two methods: `SDeMo.train!` and `StatsAPI.predict`.

We can, for example, define an hypothetical transformer that would apply the square root function to all inputs (we will not check that the values are positive to keep the code simple).

```julia
#| eval: false
"""
  SquareRoot

A transformer that turns everything into its square root.
"""
struct SquareRoot <: Transformer end
```

= Training method

The training method takes  the transformer first, then a training feature matrix, and then optionnal keyword arguments. In our case, there is no need to actually update the transformer:

```julia
#| eval: false
SDeMo.train!(::SquareRoot, args...) = nothing
```

= Prediction method

The prediction method is called before passing the data to the classifier. In our case, this would be:

```julia
#| eval: false
StatsAPI.predict(sq::SquareRoot, x::AbstractArray) = sqrt.(x)
```

Note that we are overloading `StatsAPI.predict`, which avoids namespace issues.
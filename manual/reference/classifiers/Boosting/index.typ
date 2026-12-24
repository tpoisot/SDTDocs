#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Bagging])
#show: usecase.with(related: ("Bagging",))

Bagging (bootstrap aggregating) is an ensemble method that fits the same
template `SDM` model multiple times on different bootstrapped subsets of the
training data. It reduces variance and improves generalization by combining
predictions across replicated models, each trained on a distinct sample of
instances.

A `Bagging` ensemble stores three fields:

- `model`: the base `SDM` template model
- `bags`: a vector of `(inbag, outbag)` index tuples specifying the in-sample and out-of-sample instances for each replicate
- `models`: a vector of replicated `SDM` instances copied from `model`

= Bootstrapping

Calling `bootstrap(y, X; n = 50)` (or `bootstrap(sdm; kwargs...)`) generates
`n` bootstrap samples. Rather than resampling all observations uniformly, the
function splits the labels into present and absent classes and bootstraps each
class separately with replacement:

- For each class, indices are drawn with replacement up to the class's original size and then deduplicated with `unique`.
- The deduplicated positive and negative indices are concatenated and randomly shuffled to form the in-bag
- All remaining instance indices form the out-of-bag sample

Because the two classes are bootstrapped separately, both in-bag and out-of-bag
subsets respect class balance on average. This is very important for SDMs that
can have severe class imbalance.

#calepin.elements.callout(kind: "important", title: [Deduplication])[
  Because `unique` is applied to each class's resampled indices, each instance
  appears at most once in the in-bag samples, rather than being duplicated in
  the training set of a replicate.
]

= Constructing a bagged model

A `Bagging` ensemble can be created in two ways:

- `Bagging(model::SDM, n::Integer)`: generates `n` stratified bootstrap bags from `model` and builds the ensemble.
- `Bagging(model::SDM, bags::Vector)`: builds the ensemble using a pre-defined vector of `(inbag, outbag)` tuples.

In both cases, every replicated model is copied from `model` and has its
`trained` flag reset to `false`, so constructing a `Bagging` model from an
already-trained `SDM` always produces an untrained ensemble. This does not
de-train the _template_ model.

= Things to know

- `isgeoreferenced(bagged)` returns `true` when the base `model` is georeferenced; because each replicate copies the base model, it retains all localization data
- `istrained(bagged)` returns `true` only when every replicated model in `bagged.models` is trained
- `classifier(bagged)` and `transformer(bagged)` return the classifier and transformer of the base template `model`
- `variables!(ensemble, v)` updates the variable indices on the top-level `model` and propagates the same selection to every replicate in `ensemble.models`

= Feature bagging

To further decorrelate the replicated models (as in random/rotation forests),
`bagfeatures!` samples a subset of predictor variables without replacement for
each replicate:

#table(
  columns: (auto, auto, 1fr),
  align: (left, left, left),
  [*Call*], [*Features kept*], [*Behavior*],
  [`bagfeatures!(ensemble)`],
  [Square root of the number of features (ceiled)],
  [Samples a random subset of features per replicate and sets `trained = false`.],

  [`bagfeatures!(ensemble, n)`],
  [Exactly $n$],
  [Samples features without replacement per replicate and sets `trained = false`.],
)

Because each replicate receives a different random feature subset, calling
`bagfeatures!` always un-trains the ensemble _every time it is called_.

= Out-of-bag evaluation

The `outofbag(ensemble; kwargs...)` method evaluates ensemble performance by
computing the confusion matrix from out-of-bag predictions. For each training
instance $i$:

1. It finds all replicated models for which $i$ is not an in-bag sample (i.e., models that were not trained on $i$)
2. It predicts instance $i$ using each of those models, forwarding any keyword arguments to `predict`
3. It aggregates the binary predictions using the `consensus` function
4. A single `ConfusionMatrix` is returned for all the samples; instances that appear in every model's in-bag samples are skipped

#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [AdaBoost])
#show: usecase.with(related: ("AdaBoost", ))

AdaBoost (adaptive boosting) is a sequential ensemble method that trains a
series of weak learners (replicated from a template `SDM` model) on
re-weighted versions of the training data. Unlike bagging, which trains
independent replicates in parallel, boosting focuses each new learner on the
instances misclassified by previous rounds.

An `AdaBoost` model stores six fields:

- `model`: the base `SDM` template model
- `learners`: a vector of replicated `SDM` instances copied from `model`
- `weights`: a vector of model weights ($alpha$) controlling each learner's contribution to the final ensemble
- `iterations`: the number of boosting rounds
- `w`: a vector of instance weights updated after each round
- `η`: the learning rate (defaults to `1.0`)

It is a good idea to plot the `weights` fields -- they should gradually decrease
to 0, and their cumulative sum should plateau.

= Constructing a boosted model

An `AdaBoost` ensemble is created from a base `SDM` model and a number of
boosting iterations (defaulting to `50`):

- `AdaBoost(model::SDM; iterations = 50)`
- `AdaBoost(model::SDM, n::Integer)`

Upon construction, `model` is copied into `learners` `iterations` times, all
learner weights are initialized to `0.0`, all data weights `w` are initialized
uniformly to $1 / n$ (where $n$ is the number of training instances), and the
learning rate `η` is set to `1.0`.

#calepin.elements.callout(kind: "important", title: [Sample weights])[
  This implementation trains by *resampling* instances according to their
  weights `w`, rather than training on all instances with internal sample
  weighting
]

= Things to know

- `isgeoreferenced(boosted)` returns `true` when the base `model` is georeferenced; copied learners retain all localization data
- `istrained(boosted)` returns `true` only when every learner in `boosted.learners` is trained
- `models(boosted)` returns `boosted.learners`, and `labels`, `features`, and `variables` delegate to `boosted.model`
- `threshold(boosted)` is fixed at `0.5`
- `variables!(boosted, v)` updates the variable indices on `boosted.model` and propagates the same selection to every learner in `boosted.learners`

= Hyper-parameters

The `AdaBoost` ensemble exposes one hyper-parameter:

#table(
  columns: (auto, auto, 1fr),
  align: (left, left, left),
  [*Hyper-parameter*], [*Default*], [*Role*],
  [`:η`], [`1.0`], [Learning rate scaling each learner's weight $alpha$. Must be greater than `0`.],
)

= Training

Calling `train!(b::AdaBoost; kwargs...)` first trains the base `b.model` and
resets the data weights `b.w` uniformly to $1 / n$. Any `:training` keyword
argument is filtered out before being passed to individual learners.

#calepin.elements.callout(kind: "important", title: [Transformers and learners])[
  Any transformers attached to the learners are trained, in order to avoid data
  leakage from the base model.
]

For each boosting iteration $t = 1, dots, "iterations"$, the algorithm:

1. Draws `length(labels(learner))` training indices with replacement according to the current instance weights `b.w`
2. Trains the $t$-th learner on the resampled indices
3. Computes the weighted error $epsilon$ as the sum of `b.w` over all misclassified instances ($y != hat(y)$)
4. Computes and stores the learner weight using logistic cross-entropy loss
5. Updates the instance weights using the margin $m = y dot hat(y)$

#calepin.elements.callout(kind: "important", title: [We all make mistakes sometimes])[
  Because the model weight can be negative when $epsilon > 0.5$, some learners
  may carry negative weights; their predictions are automatically flipped at
  prediction time.
]

= Prediction

The individual learner are predicted with `threshold = true`. Each binary
prediction is multiplied by its weight `b.weights[i]`, and summed across all
iterations. The weighted sum is divided by the total absolute weight. If
`threshold` is `true` (the default), the result is thresholded at `>= 0.5` with
no option to change it (as this is used internally to assign a weight to each
learner) to return a `Bool` value.

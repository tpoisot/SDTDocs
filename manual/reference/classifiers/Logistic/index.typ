#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Logistic])
#show: usecase.with(
  related: ("Logistic",),
)

Logistic regression predicts species occurrence by fitting a linear model to
environmental variables and transforming the result into a probability. It is a
fast, interpretable baseline classifier that can also capture quadratic
responses and pairwise interactions between variables.

Before fitting the model, each predictor $x_j$ is standardized using the
training mean $mu_j$ and standard deviation $sigma_j$:

$
  tilde(x)_j = (x_j - mu_j) / sigma_j
$

This allows `Logistic` to be used with any data transformation. The
standardization is applied automatically at predict time, and is leakage-free.

The linear predictor combines an intercept, the standardized features, and any
enabled interaction terms:

$
  z = beta_0 + beta_1 tilde(x)_1 + beta_2 tilde(x)_2 + ... + beta_n tilde(x)_n
$

This is transformed into a presence probability via the logistic sigmoid:

$
  accent(y, hat) = 1 / (1 + "exp"(-z))
$

Parameters are updated to minimize the binary cross-entropy loss against the
observed label $y$ (`1` for presence, `0` for absence):

$
  cal(L) = - (y "log" accent(y, hat) + (1 - y) "log" (1 - accent(y, hat)))
$

This is the same optimization target as in `NeuralNetwork`. The regularization
is L2, and its strength is controlled with `:λ`.

= Things to know

- Logistic regression and gradient descent are _really_ good at estimating probabilities. It may not be necessary to calibrate the model (but do check)
- Enabling `:all` interactions increases the number of parameters quadratically with the number of features; increase `:λ` or use early stopping on small datasets

= Hyper-parameters

The hyper-parameters for `Logistic` and their default values are listed in this
table. Internally, `:patience` and `:min_delta` are validated before training.

#table(
  columns: (auto, auto, 1fr),
  align: (left, left, left),
  [*Hyper-parameter*], [*Default*], [*Role*],
  [`:η`], [`0.01`], [Learning rate for gradient descent.],
  [`:λ`], [`0.1`], [L2 regularization coefficient.],
  [`:interactions`], [`:all`], [Feature interaction mode (`:none`, `:self`, or `:all`).],
  [`:epochs`], [`2000`], [Maximum training epochs.],
  [`:patience`], [`25`], [Epochs without improvement before early stopping.],
  [`:min_delta`], [`1e-4`], [Minimum improvement required to reset `:patience`.],
  [`:record`], [`false`], [Whether to record training loss, validation loss, and parameters.],
)

== Learning

The `:interactions` hyper-parameter controls higher-order terms between
standardized features. The three options are `:none` (intercept and linear
features only), `:self` (adds squared terms), and `:all` (adds squared terms and
pairwise linear interactions).

Training runs full-batch gradient descent for up to `:epochs` epochs using the
learning rate `:η` and L2 regularization `:λ`. The default values gave "good
enough" results for some of the datasets used in testing, balancing predictive
performance and speed.

== Early stopping & reporting

When validation data are passed because the `train!` call specifies indices with
the `training` keyword, `Logistic` uses the non-included instances as a
validation dataset. This enables both history recording and early stopping to
evaluate and prevent overfitting.

When `:record` is `true`, each epoch appends the training loss, validation loss
(when validation data are present), and a copy of the parameter vector $theta$
to the `history` field (`training`, `validation`, and `parameters`).

Early stopping occurs when the validation loss fails to improve by `:min_delta`
over `:patience` consecutive epochs. Early stopping will _not_ return the model
with degraded performance; it restores the parameters `θ` to the best solution
observed before the `:patience` window.

// #import "/.calepin/calepin.typ" as calepin
// #import "/assets/usecase.typ": usecase

#set document(title: [Neural Network classifier])
// #show: usecase.with(
//   related: ("NeuralNetwork",),
// )

A neural network classifier (multi-layer perceptron, with only dense layers) predicts species occurrence by passing environmental variables through connected layers. Each layer combines outputs from the previous one to capture non-linear relationships and variable interactions directly from the data. They are very good at predicting complex relationships, but also very prone to overfitting.

Before entering the network, each predictor $x_j$ is standardized using the training mean $mu_j$ and standard deviation $sigma_j$:

$
  tilde(x)_j = (x_j - mu_j) / sigma_j
$

This is important, as it allows `NeuralNetwork` to be used with any data transformation. The standardization will be applied automatically at predict time, and is leakage-free.

Starting from $h^((0)) = tilde(x)$, each hidden layer applies the following operation:

$
  h^((l)) = g(W^((l)) h^((l - 1)) + b^((l)))
$

Here, $W^((l))$ is the weight matrix, $b^((l))$ is the bias vector, and $g$ is a non-linear activation function (detailed later). The final layer maps the last hidden representation to a presence probability via the logistic sigmoid:

$
  accent(y, hat) = [(1 + "exp"(-(W^((L)) h^((L - 1)) + b^((L)))))]^(-1)
$

This is generally considered best practice for binary classification.

Weights and biases are updated to minimize the binary cross-entropy loss against the observed label $y$ (`1` for presence, `0` for absence):

$
  cal(L) = - (y "log" accent(y, hat) + (1 - y) "log" (1 - accent(y, hat)))
$

This is the same optimization target as in `Logistic`, and should ensure that the output of the neural network is close to a probability estimate. Regardless, usual caveats about calibration apply.

= Things to know

- Weight initialization is random
- Small datasets overfit easily: combine `:dropout`, `:weight_decay`, and tune the patience parameter for early stopping

= Hyper-parameters

The `NeuralNetwork` has a lot of hyper-parameters (more so than the other classifiers), and their default values are listed in this table. Internally, the hyper-parameters will be checked before training.

#table(
  columns: (auto, auto, 1fr),
  align: (left, left, left),
  [*Hyper-parameter*], [*Default*], [*Role*],
  [`:hidden_layers`], [`[16, 8]`], [Hidden layer sizes. The input and output layers are built-in.],
  [`:activation`], [`relu`], [Hidden layer activation function.],
  [`:dropout`], [`0.0`], [Dropout probability on hidden layers.],
  [`:weight_decay`], [`0.0`], [L2 weight decay coefficient.],
  [`:clip_norm`], [`0.0`], [L2 gradient norm clipping threshold (`0.0` disables).],
  [`:optimizer`], [`:adam`], [Update rule (`:adam`, `:momentum`, or `:sgd`).],
  [`:epochs`], [`500`], [Maximum training epochs.],
  [`:η`], [`0.005`], [Learning rate.],
  [`:β₁`], [`0.9`], [First-moment / momentum decay rate (`:adam` and `:momentum`).],
  [`:β₂`], [`0.999`], [Second-moment decay rate (`:adam` only).],
  [`:batch_size`], [`32`], [Mini-batch size per step.],
  [`:patience`], [`25`], [Epochs without improvement before early stopping.],
  [`:min_delta`], [`1e-4`], [Minimum improvement required to reset `:patience`.],
  [`:record`], [`false`], [Whether to record the changes in training and validation loss.],
)

== Architecture & initialization

Input and output sizes are inferred during `train!`. For this reason, `:hidden_layers` is only storing the _internal_ layers.

Any _scalar_ Julia function can be passed to `:activation` (backprop will use finite differences), while built-in options use exact derivatives:

#table(
  columns: (auto, auto, 1fr),
  align: (left, left, left),
  [*Activation*], [*Function*], [*Definition*],
  [ReLU (default)], [`relu`], [$g(z) = max(0, z)$],
  [Leaky ReLU], [`leaky_relu`], [$g(z) = cases(z & "if" z > 0, 0.01 z & "otherwise")$],
  [Hyperbolic tangent], [`tanh`], [$g(z) = ("exp"(z) - "exp"(-z)) / ("exp"(z) + "exp"(-z))$],
  [Logistic sigmoid], [`sigmoid`], [$g(z) = 1 / (1 + "exp"(-z))$],
  [Swish], [`swish`], [$g(z) = z / (1 + "exp"(-z))$],
)

The biases are set to 0 initially, and the weights are drawn from a Gaussian with mean 0. The scale parameter depends on the number of included features ($n_"in"$) and the scaling function. For (leaky) ReLU and Swish, this uses He scaling ($2n_"in"^(-1)$), and all other functions uses Xavier-Glorot scaling ($n_"in"^(-1)$).

== Regularization

There are a three mechanisms to prevent overfitting.

The first is dropout (`:dropout`). During training, hidden units are randomly zeroed, and active units are rescaled by $(1 - "dropout")^(-1)$. This is _not_ applied during evaluation/prediction. Higher values of `:dropout` require longer training but should slow down overfitting.

The second is weight decay (`:weight_decay`), where the weights are decreased every training step, proportionally to the learning rate, according to $W arrow.l W (1 - eta times w)$, where $w$ is the value of `:weight_decay`.

Finally, we can clip the gradients when they get too large, according to `:clip_norm`, which is the maximum L2 norm allowed before rescaling takes place. Rescaled gradients means that the update steps have the correct relative magnitudes and directions, but the update steps taken are smaller. This is particularly important when the dispersal of instances in the space of variables is large (surprising instances risk creating larger moves).

== Optimization

Training iterates over shuffled mini-batches of size `:batch_size` for up to `:epochs` epochs, updating each parameter $theta$ with mini-batch gradient $g_t$ at step $t$. The shuffled nature of the process is important, as it allows looking at unique combinations of training data at every epoch. Note that we do not enforce class balance within the mini-batches.

The Adam optimizer (`:adam`, default) uses an adaptive per-parameter step size using `:β₁` and `:β₂`:

$
  m_t &= beta_1 m_(t-1) + (1 - beta_1) g_t, quad & accent(m, hat)_t &= m_t / (1 - beta_1^t) \
  v_t &= beta_2 v_(t-1) + (1 - beta_2) g_t^2, quad & accent(v, hat)_t &= v_t / (1 - beta_2^t) \
  theta_t &= theta_(t-1) - eta dot accent(m, hat)_t / (sqrt(accent(v, hat)_t) + epsilon)
$

The momentum optimizer (`:momentum`) performs velocity-damped updates using only `:β₁`:

$
  m_t & = beta_1 m_(t-1) + g_t \
  theta_t & = theta_(t-1) - eta dot m_t
$

Momentum often benefits from a larger `:η` in order to circumvent the effect of the dampening, and we suggest to start from values in the `0.01`–`0.05` range.

The final optimizer is stochastic gradient descent (`:sgd`), which performs direct gradient updates:

$
  theta_t = theta_(t-1) - eta dot g_t
$

== Early stopping & reporting

When validation data are passed because the `train!` call specifies indices with the `training` keyword, `NeuralNetwork` will have access to the non-included instances as a validation dataset. This enables _both_ advanced reporting and early stopping, two core mechanisms to evaluate/prevent overfitting. Validation loss is checked after each epoch, and if `:record` is `true`, will be stored in the `history` field (`training` and `validation` vectors, same naming convention as `crossvalidate`).

Early-stopping occurs when the loss fails to improve by `:min_delta` over `:patience` consecutive epochs. Importantly, the early stopping will _not_ return the model with degraded performances, but will restore the weights and biases to the previous best solution at the beginning of the `:patience` epochs.
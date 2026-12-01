#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#set document(title: [Logistic classifier])
#show: usecase.with(
  related: ("Logistic",),
)

Logistic regression works by first estimating a linear model of the form

$
  z = beta_0 + beta_1 x_1 + beta_2 x_2 + ... + beta_n x_n
$

This is then turned into a logistic prediction with

$
  accent(y, hat) = 1 / (1 + "exp"(-z))
$

The loss function is the cross-entropy loss,

$
  cal(L) = - (y "log" accent(y, hat) + (1 - y) "log" (1 - accent(y, hat)))
$

The regularization is L2, and the regularization rate can be changed with the hyper-parameters.

= Things to know

- Logistic regression and gradient descent is _really_ good at the estimation of probabilities. It may not be necessary to calibrate the model (but do check)

= Hyper-parameters

== Learning

The `:interactions` hyper-parameters is used to allow higher-order interactions between features. The three options are `:none` (only features), `:self` (features, and features squared), and `:all` (features, features squared, and linear interactions between terms).

Learning lasts for `:epochs` epochs of gradient descent. The learning itself is determined by the learning rate `:η`, and the regularization parameter `:λ`. The default values gave "good enough" results for some of the datasets we use for testing, which means that they give decent predictive performance decently rapidly.

== Reporting

The `:verbose` hyper-parameter regulates whether the model will print information about the loss on the training and (when available) testing data. By default, models are _not_ verbose. When the verbose hyper-parameter is set to `true`, messages will be reported at an interval decided by `:verbosity` (an interval of training epochs).
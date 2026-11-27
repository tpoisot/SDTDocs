#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#show: usecase.with(
  name: [Logistic],
  id: <logistic>,
  related: ("Logistic",),
)


= Things to know

- Logistic regression and gradient descent is _really_ good at the estimation of probabilities. It may not be necessary to calibrate the model (but do check)

= Hyper-parameters

== Learning

`:interactions`

`:eta`

`:lambda`

== Reporting

The `:verbose` hyper-parameter regulates whether the 

`:verbosity`
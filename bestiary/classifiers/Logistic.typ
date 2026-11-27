#import "/.calepin/calepin.typ" as calepin
#import "/.pages/usecase.typ": usecase

#show: usecase.with(
  name: [Logistic classifier],
  id: <logistic>,
  related: ("Logistic",),
)


= Things to know

= Hyper-parameters

== Learning

`:interactions`

`:eta`

`:lambda`

== Reporting

The `:verbose` hyper-parameter regulates whether the 

`:verbosity`
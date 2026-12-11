#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Z-score])
#show: usecase.with(
  related: ("ZScore",),
)

The `ZScore` transformer is used to ensure that the _training_ data will, per-feature, have mean of 0 and unit variance. Note that the classifiers that _require_ unitless features will apply this transformation regardless.

The transformation is applied very strictly on the training data only, and the resulting transformer will have, for each feature $f$, two parameters $mu_f$ and $sigma_f$, which correspond to the the observed mean and standard deviation.

Each new instance $bold(x)$, at prediction time, is then transformed so that for each feature $f$, the value passed to the classifier is $(x_f - mu_f) sigma_f^(-1)$.

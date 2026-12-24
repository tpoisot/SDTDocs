#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [BIOCLIM])
#show: usecase.with(related: ("BIOCLIM",))

BIOCLIM is a presence-only envelope classifier that predicts species occurrence
by measuring how central a new observation is within the empirical distribution
of each environmental variable at known presence locations #cite(<nix86bioge>).
BIOCLIM was one of the first SDMs algorithms #cite(<busb91biocl>).

BIOCLIM differs slightly from other classifiers in that it is an extremely weak
learner that does not gives important to absences. It builds a marginal
empirical cumulative distribution function (ECDF) for every predictor variable
using only the presence observations. This is a very fast classifier to train,
but one that entirely ignores the distribution of instances _within_ the range
of the distribution. Nevertheless, it is useful as a baseline.

For a predictor variable $i$, the ECDF evaluated at a value $x_i$ gives the
proportion of training presences with values less than or equal to $x_i$:

$
  F_i(x_i) in [0, 1]
$

Cumulative probabilities are turned into a symmetric centrality score by folding
values above the median ($0.5$) back down:

$
  s(q) = cases(
    1 - q & "if" q >= 0.5,
    q & "otherwise"
  )
$

This maps extreme values in either tail (near $0$ or $1$) to $0$, and the median
($0.5$) to $0.5$. The final prediction for an observation vector $x$ takes the
most limiting variable (the minimum score across all predictors) and rescales
it by $2.0$ to span $[0, 1]$:

$
  hat(y)(x) = 2.0 dot.op min_i s(F_i(x_i))
$

This is exactly equivalent to re-scaling each score by two and taking the
minimum. The interpretation of this score is straightforward: to achieve a score
of $1$, an occurrence must be _exactly_ at the median value for its most
limiting variable. Because BIOCLIM looks at the _most_ limiting variable, its
predictions can have strong boundary effects in space when the most limiting
variable changes.

= Things to know

- `BIOCLIM` is a presence-only model; absences are ignored during training
- Predictor standardization is not required (nor applied internally), since each
  variable is evaluated strictly through its own empirical quantile distribution
- Because the final score relies on the minimum across all variables, a single
  extreme environmental value will drive the entire prediction toward 0; note
  that during cross-validation, and therefore during the optimization of the
  threshold, absences _are_ used, which is a departure from the original
  description of BIOCLIM

= Hyper-parameters

The `BIOCLIM` classifier has no tunable hyper-parameters.

= Prediction

To predict on a new observation vector $x$, the classifier evaluates each stored
ECDF, turns it into a score, and returns twice the minimal score across all
variables. When called on a matrix `X` of observations (columns), it applies
this prediction across columns and returns a vector of scores.

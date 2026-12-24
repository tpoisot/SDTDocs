#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Decision tree])
#show: usecase

A decision tree classifier predicts species occurrence by recursively
partitioning the environmental space, and identifying the optimal variable and
value to separate presences and absences.

Starting from a single root node containing all training instances, each split
divides a node into left and right children to separate presences from absences
as much as possible. As detailed in the following paragraphs, this approach is
done greedily. Decision trees are easy to interpret and handle non-linear
interactions without feature scaling, but can very easily overfit on small
datasets. The packages attempts to mitigate this issue by relying on tree
pruning and tree-size parameters.

At each internal node, prediction routes an observation $x$ to the left or right
child node based on a single predictor variable $j$ and threshold $t$:

$
  text("child")(x) = cases(
    text("left") & "if" x_j < t,
    text("right") & "otherwise"
  )
$

When a leaf node (tip) is reached, the predicted value is the proportion of
presences $p$ among the training instances that fell into that node. This value
represents the model score, is usually a good approximation of a true
probability, and is thresholded post model training.

Splits are chosen greedily to maximize the information gain computed from binary
Shannon entropy. For a node with presence proportion $p$ (where $p$ is the mean
of the binary labels $y in {0, 1}$), the entropy is:

$
  H(p) = cases(
    0 & "if" p in {0, 1},
    - (p log_2 p + (1 - p) log_2 (1 - p)) & "otherwise"
  )
$

For a candidate split into left and right subsets containing fractions
$p_"left"$ and $p_"right"$ of the node's instances, with respective class
proportions $accent(y, macron)_"left"$ and $accent(y, macron)_"right"$, the
information gain is:

$
  "IG" = H(p) - p_"left" H(accent(y, macron)_"left") - p_"right" H(accent(y, macron)_"right")
$

The classifier tests every unique value of every predictor variable in the
node's subset and selects the split with the highest strictly positive
information gain ($"IG" > 0$). If a node is pure ($H(p) = 0$) or no positive
gain is found, splitting stops for this node.

= Things to know

- Decision trees do not require predictor standardization (nor do they apply it internally)
- Pure leaves (with all presences or all absences) have entropy `0.0` and automatically become terminal

= Hyper-parameters

The `DecisionTree` classifier has two hyper-parameters, whose default values are listed below.

#table(
  columns: (auto, auto, 1fr),
  align: (left, left, left),
  [*Hyper-parameter*], [*Default*], [*Role*],
  [`:maxnodes`], [`12`], [Maximum number of leaf nodes (tips) retained _after_ pruning.],
  [`:maxdepth`], [`7`], [Maximum depth of the tree during growth.],
)

Together, `:maxdepth` and `:maxnodes` control the complexity. A tree of depth
$d$ can have up to $2^d$ leaves, so increasing `:maxdepth` allows the model to
capture higher-order interactions _during the tree growth phase_. During the
pruning phase, `:maxnodes` caps the total numnber of leave nodes. Keeping both
values small yields a simpler (and probably more generalizable) tree.

#calepin.elements.callout(kind: "tip", title: [Stumps])[
  Setting both `:maxdepth` to `1` and `:maxnodes` to `2` produces a decision
  stump with a single split and two leaves.
]

= Prediction

To predict on a new observation vector $x$, the classifier traverses from the
root down to a leaf by checking $x["variable"] < "value"$ at each internal node,
and returning the leaf's stored probability (a `Float64` between `0.0` and
`1.0`). When called on a matrix `X` of observations (columns), it applies this
traversal across columns and returns a vector of predictions.

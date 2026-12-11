#import "/.calepin/calepin.typ" as calepin
#import "/assets/usecase.typ": usecase

#set document(title: [Naive Bayes classifier])
#show: usecase.with(
  related: ("NaiveBayes",),
)

The Naive Bayes classifier relies on Bayes' formula to estimate the presence of a species based on the observed distribution of data at locations where the species is present or absent. Specifically, 

$
  P(+ | x) = (P(+))/(P(x)) P(x | +)
$

where $P(+)$ is the prior on species presence (by default, it is set to the species prevalence in the training data), and $P(x)$ is the evidence ($1 + P(x) times (P(x | +)-P(x | -))$, which follows from $P(+|x)+P(- | x) = 1$).

The likelihood $P(x | +)$ assumes a Gaussian distribution over several variables with means $mu_f$ and standard deviation $sigma_f$, and is 

$
  P(x | +) = product_f P(x_f | cal(N)(mu_f, sigma_f))
$

Naive Bayes classifier is, despite its simplicity, often a very effective model #cite(<kupe14myste>).

= Things to know

- NBC is a weak-ish learner, but very fast to train
- The resulting model scores are usually biased towards 0 or 1 as a result of the multiplication involved in the calculation of the likelihood, and will therefore often require calibration
- Because of the multiplication involved in the liakelihood calculation, NBC is extremely sensitive to the choice of variables, and therefore model training _must_ involve some form of variable selection

= Hyper-parameters

The `NaiveBayes` type has a single hyper-parameter, `:prior`, which is by default set to the prevalence of the species presence in the training data. This parameter can be changed _after_ training to reflect another assumption about the presence, although our own anecdotal observations suggests it always decreases model performance.
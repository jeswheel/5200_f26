library(lme4)
library(lmerTest)

set.seed(5200)

# Create the experimental design grid (160 total observations)
# 2 Backgrounds x 10 Raters per Background x 4 Cheese Types x 2 Bites
cheese <- expand.grid(
  Bite = factor(1:2),
  Type = factor(c("Cheddar", "Gouda", "Brie", "Swiss")),
  Rater = factor(1:10), # Coded 1-10 within each Background!
  Background = factor(c("Rural", "Urban"))
)

# Define Fixed Effects (on a 0-100 hedonic rating scale)
mu <- 70

# Background main effect (alpha_i)
alpha <- c(Rural = 1, Urban = -1)

# Cheese Type main effect (gamma_k)
gamma <- c(Cheddar = 5, Gouda = 2, Brie = -4, Swiss = -3)

# Background x Type interaction (alpha*gamma_ik)
# (e.g., Urban raters prefer Brie more; Rural raters prefer Cheddar more)
ag_int <- matrix(
  c( 3,  0, -4,  1,   # Rural: Cheddar, Gouda, Brie, Swiss
     -3,  0,  4, -1),  # Urban: Cheddar, Gouda, Brie, Swiss
  nrow = 2, byrow = TRUE,
  dimnames = list(c("Rural", "Urban"), c("Cheddar", "Gouda", "Brie", "Swiss"))
)

# Generate Random Effects
# Unique groupings for simulation
rater_id <- interaction(cheese$Background, cheese$Rater)
rater_type_id <- interaction(cheese$Background, cheese$Rater, cheese$Type)

# Rater effect: beta_j(i) ~ N(0, sd = 5) -> Variance = 25
beta_rater <- rnorm(nlevels(rater_id), mean = 0, sd = 5)
names(beta_rater) <- levels(rater_id)

# Rater x Type interaction: (beta*gamma)_jk(i) ~ N(0, sd = 3) -> Variance = 9
bg_rater_type <- rnorm(nlevels(rater_type_id), mean = 0, sd = 3)
names(bg_rater_type) <- levels(rater_type_id)

# Residual error across bites: epsilon_l(ijk) ~ N(0, sd = 2) -> Variance = 4
eps <- rnorm(nrow(cheese), mean = 0, sd = 2)

# Assemble the response variable (score)
cheese$score <- round(
  mu +
    alpha[as.character(cheese$Background)] +
    gamma[as.character(cheese$Type)] +
    mapply(function(b, t) ag_int[b, t],
           as.character(cheese$Background),
           as.character(cheese$Type)) +
    beta_rater[as.character(rater_id)] +
    bg_rater_type[as.character(rater_type_id)] +
    eps,
  digits = 0
)

# Preview the data
head(cheese)

cheese <- cheese |>
  dplyr::select(Rater, Background, Type, Bite, score)

write.csv(cheese, "SimulatedCheese.csv", row.names = FALSE)

# Fit the model from the slide
# mod_cheese <- lmer(score ~ Type * Background +
#                      (1 | Background:Rater) +
#                      (1 | Background:Rater:Type),
#                    data = cheese)
# # 
# summary(mod_cheese)
# anova(mod_cheese)



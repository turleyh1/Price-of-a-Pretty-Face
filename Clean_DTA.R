library(readr)
library(haven)
library(tidyverse)
library(writexl)
library(labelled)
library(ggplot2)

# Use local filepath
my_data <- read_dta("~/Downloads/wls_main_public_2026_v1/wls_main_public_2026_v1.dta")
# 19046 observations of 12864 columns

lookfor(my_data, 'keyword')

my_subset <- my_data |>
  select(
    height = r06_z_x010rec_q,
    looks = r06_z_a103rea_i,
    iq = ad_g_gwiiq_j,
    income = r06_z_pu50rec_i,
    sex = sd_z_sexrsp,
    bmi = ad_g_srbmi,
    respid=respidpub,
    waist = r06_z_x457re_i
  ) |>
  filter(
    height >= 0,
    looks >= 0,
    iq >= 0,
    income > 15080,
    waist > 0,
    bmi > -4
  ) |>
  na.omit()

my_subset$sex <- my_subset$sex-1

p <- my_subset %>%
  summarise(across(everything(), n_distinct))
# 2736 unique respid values, indicating all observations are of different people.

write_csv(my_subset, "~/Downloads/wls_main_public_2026_v1/wls_subset.csv")

# Read in the data
df <- read.csv("~/Downloads/wls_main_public_2026_v1/wls_subset.csv")

## Take a first look
df |>
  pivot_longer(
    cols = c(height, looks, iq, bmi, waist, sex),
    names_to = "predictor",
    values_to = "value"
  ) |>
  ggplot(aes(x = value, y = income)) +
  geom_point(alpha = 0.65) +
  facet_wrap(~ predictor, scales = "free_x") +
  labs(
    x = NULL,
    y = "income",
    title = "Income compared with each predictor"
  )

cor_long <- as.data.frame(as.table(cor(df))) |>
  as_tibble() |>
  rename(
    var_1 = Var1, 
    var_2 = Var2, 
    correlation = Freq
  )

ggplot(cor_long, aes(x = var_1, y = var_2, fill = correlation)) +
  geom_tile(color = "white") +
  geom_text(aes(label = round(correlation, 2))) +
  scale_fill_gradient2(midpoint = 0, limits = c(-1, 1)) +
  coord_equal()

## Fit an additive log-level model
model_fit <- lm(log(income) ~ height + looks + iq + bmi + waist + sex, data = df)  
summary(model_fit)
par(mfrow = c(2, 2))

# 2. Plot the model with a custom panel function for the smooth lines
plot(model_fit, 
     pch = 16,                                      
     col = adjustcolor("dodgerblue4", alpha.f = 0.4),
     lwd = 2,                                       
     cex.id = 0.8,                                  
     cex.main = 1.1,
     # Override the default panel to safely pass col.smooth
     panel = function(x, y, ...) panel.smooth(x, y, col.smooth = "darkorange", ...)) 

# 3. Add an overall title to the entire 2x2 grid
mtext("Diagnostic Plots for Income Model", side = 3, outer = TRUE, line = 0, font = 2, cex = 1.3)

# 4. Reset the plot window back to default when finished
par(mfrow = c(1, 1), las = 0, bty = "o", mar = c(5, 4, 4, 2) + 0.1, oma = c(0, 0, 0, 0))

## VIF Plots
library(car)
vif_values <- vif(model_fit)

# Convert the results into a dataframe for ggplot
vif_df <- data.frame(
  Variable = names(vif_values),
  VIF = vif_values
)

# Create the multicollinearity plot
ggplot(vif_df, aes(x = reorder(Variable, VIF), y = VIF)) +
  geom_bar(stat = "identity", fill = "dodgerblue4", alpha = 0.8, width = 0.6) +
  # Add a threshold line at 5 (dark orange for high contrast)
  geom_hline(yintercept = 5, color = "darkorange", linetype = "dashed", linewidth = 1.2) +
  coord_flip() + # Flip axes to make variable names easy to read
  theme_minimal() +
  labs(
    title = "Multicollinearity Check (Variance Inflation Factor)",
    subtitle = "Values approaching or crossing the orange line (VIF = 5) indicate problematic overlap",
    x = "Predictor Variable",
    y = "VIF Score"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    axis.title = element_text(face = "bold")
  )

df$sex_factor <- as.factor(df$sex)

# Plot Income vs IQ, split by Sex
ggplot(df, aes(x = iq, y = income, color = sex_factor)) +
  geom_point(alpha = 0.3) + # Lighter alpha because there are many points
  # Add separate trend lines for each sex
  geom_smooth(method = "lm", se = FALSE, linewidth = 1.2) +
  # Manually assign the previous basic R colors
  scale_color_manual(
    values = c("dodgerblue4", "darkorange"), 
    name = "Sex",
    labels = c("Male", "Female") # Adjust these labels based on WLS coding
  ) +
  theme_minimal() +
  labs(
    title = "Interaction Check: Does the IQ Premium differ by Sex?",
    x = "IQ Score (Standardized)",
    y = "Annual Income"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    axis.title = element_text(face = "bold"),
    legend.position = "bottom"
  )

## Interaction terms
library(patchwork)
# 1. Plot Income vs Waist, split by Sex
p_waist <- ggplot(df, aes(x = waist, y = income, color = sex_factor)) +
  geom_point(alpha = 0.3) + 
  geom_smooth(method = "lm", se = FALSE, linewidth = 1.2) +
  scale_color_manual(
    values = c("dodgerblue4", "darkorange"), 
    name = "Sex",
    labels = c("Male", "Female") 
  ) +
  theme_minimal() +
  labs(
    title = "Income by Waist Circumference",
    x = "Waist Size",
    y = "Annual Income (USD)"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 12),
    axis.title = element_text(face = "bold")
  )

p_bmi <- ggplot(df, aes(x = bmi, y = income, color = sex_factor)) +
  geom_point(alpha = 0.3) + 
  geom_smooth(method = "lm", se = FALSE, linewidth = 1.2) +
  scale_color_manual(
    values = c("dodgerblue4", "darkorange"), 
    name = "Sex",
    labels = c("Male", "Female") 
  ) +
  theme_minimal() +
  labs(
    title = "Income by BMI",
    x = "Body Mass Index (BMI)",
    y = "Annual Income (USD)"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 12),
    axis.title = element_text(face = "bold")
  )

# 3. Combine them side-by-side using patchwork
(p_waist + p_bmi) +
  # Collect the duplicate legends into a single legend at the bottom
  plot_layout(guides = "collect") & 
  theme(legend.position = "bottom") &
  # Add an overarching master title
  plot_annotation(
    title = "Interaction Checks: Do Physical Premiums/Penalties Differ by Sex?",
    theme = theme(plot.title = element_text(face = "bold", size = 14, hjust = 0.5))
  )

## Waist Quantiles
df <- df |>
  mutate(
    waist_group = cut(
      waist, 
      breaks = quantile(waist, probs = c(0, 0.33, 0.66, 1), na.rm = TRUE), 
      labels = c("Small", "Medium", "Large"), 
      include.lowest = TRUE
    )
  )

# 2. Plot Income vs BMI, split by the new Waist groups
ggplot(df, aes(x = bmi, y = income, color = waist_group)) +
  geom_point(alpha = 0.3) + 
  # Add separate trend lines for each waist group
  geom_smooth(method = "lm", se = FALSE, linewidth = 1.2) +
  # Use three distinct, basic R colors
  scale_color_manual(
    values = c("dodgerblue4", "forestgreen", "darkorange"), 
    name = "Waist Size"
  ) +
  theme_minimal() +
  labs(
    title = "Interaction Check: Does the BMI Effect Depend on Waist Size?",
    x = "Body Mass Index (BMI)",
    y = "Annual Income (USD)"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    axis.title = element_text(face = "bold"),
    legend.position = "bottom"
  )

## Log-level model
model2 <- lm(log(income) ~ height + looks + bmi + waist + sex + iq, data = df)  
summary(model2)

par(mfrow = c(2, 2))
plot(model2, 
     pch = 16,                                      
     col = adjustcolor("dodgerblue4", alpha.f = 0.4),
     lwd = 2,                                       
     cex.id = 0.8,                                  
     cex.main = 1.1,
     # Override the default panel to safely pass col.smooth
     panel = function(x, y, ...) panel.smooth(x, y, col.smooth = "darkorange", ...)) 
mtext("Diagnostic Plots for Income Model", side = 3, outer = TRUE, line = 0, font = 2, cex = 1.3)
par(mfrow = c(1, 1), las = 0, bty = "o", mar = c(5, 4, 4, 2) + 0.1, oma = c(0, 0, 0, 0))
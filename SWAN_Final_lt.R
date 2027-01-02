# Menopausal symptom patterns in SWAN Visit 6
# Lackshana Thiruchelvam | December 2026
# Exploratory analysis developed through a guided R learning project.

# Install once if needed: install.packages(c("dplyr", "ggplot2", "cluster"))
library(dplyr)
library(ggplot2)
library(cluster)

# Choose the extracted R data file, not the ZIP archive.
data_env <- new.env()
load(file.choose(), envir = data_env)
swan <- data_env[["da31181.0001"]]
stopifnot(is.data.frame(swan))


# 1. Select variables
symptoms <- c("HOTFLAS6", "NITESWE6", "IRRITAB6", "FEELBLU6",
              "STIFF6", "FORGET6", "TRBLSLE6", "WAKEUP6")


print(dim(swan))
print(table(swan$HOTFLAS6, useNA= 'ifany'))
print(symptoms %in% names(swan))

# 2. Data cleaning and ordinal coding
swan_clean <- swan %>%
  select(AGE6, STATUS6, all_of(symptoms))
print(dim(swan_clean))
str(swan_clean)

print(lapply(swan_clean[symptoms], table,useNA= 'ifany'))
print(table(swan_clean$HOTFLAS6))
print(lapply(swan_clean[symptoms], levels))
print(colSums(is.na(swan_clean)))
print(round(colMeans(is.na(swan_clean)) * 100,2))
print(table(swan_clean$STATUS6,useNA= 'ifany'))
# Check the imported category codes before interpreting factor positions.
code_order <- function(x, n) {
  is.factor(x) && nlevels(x) == n &&
    identical(sub("^\\(([0-9]+)\\).*", "\\1", levels(x)), as.character(seq_len(n)))
}
stopifnot(all(vapply(swan_clean[symptoms], code_order, logical(1), n = 5)),
          code_order(swan_clean$STATUS6, 8))
swan_clean = swan_clean %>%
  mutate(across(all_of(symptoms), as.ordered))
str(swan_clean)
print(sum(complete.cases(swan_clean[symptoms])))
print(mean(complete.cases(swan_clean[symptoms]))*100)

# 3. Complete symptom responses
swan_complete = swan_clean[
  complete.cases(swan_clean[symptoms]), ]
print(dim(swan_complete))
print(nrow(swan_clean) - nrow(swan_complete))
print(round((1 - nrow(swan_complete) / nrow(swan_clean)) * 100, 2))
print(colSums(is.na(swan_complete[symptoms])))
print(mean(swan_complete$AGE6, na.rm= TRUE))
print(sd(swan_complete$AGE6, na.rm=TRUE))
print(table(swan_complete$STATUS6, useNA= 'ifany'))

# 4. Missing data assessment
swan_clean = swan_clean %>%
  mutate(Included = complete.cases(swan_clean[symptoms]))
print(table(swan_clean$Included))
print(swan_clean %>%
  group_by(Included) %>%
  summarise(
    Mean_Age = mean(AGE6, na.rm = TRUE),
    SD_Age= sd(AGE6, na.rm= TRUE),
    N= n()
    ))
status_table = table( swan_clean$Included,
                      swan_clean$STATUS6,
                      useNA = 'ifany')
print(round(prop.table(status_table, margin = 1) * 100, 2))

# 5. Exploratory visualisation
age_plot <- ggplot(swan_complete, aes(x= AGE6)) +
  geom_histogram(binwidth = 1,
                 fill= 'steelblue',
                 colour = 'white') +
  labs(
    title= 'Age Distribution of SWAN Participants',
    x= 'Age(years)',
    y= 'Number of Participants') +
  theme_minimal()
ggsave("age_distribution.png", plot = age_plot, width = 8, height = 5, dpi = 300)
print(summary(swan_complete$AGE6))

symptom_prevalence = sapply(
  swan_complete[symptoms],
  function(x) mean(as.integer(x) > 1)* 100
)
print(round(symptom_prevalence, 2))
symptom_summary = data.frame(
  Symptom = names(symptom_prevalence),
  Percentage= as.numeric(symptom_prevalence)
)

symptom_labels <- c(
  HOTFLAS6 = "Hot flushes",
  NITESWE6 = "Night sweats",
  IRRITAB6 = "Irritability",
  FEELBLU6 = "Low mood",
  STIFF6 = "Joint stiffness",
  FORGET6 = "Forgetfulness",
  TRBLSLE6 = "Difficulty falling asleep",
  WAKEUP6 = "Nighttime waking"
)

prevalence_plot <- ggplot(symptom_summary,
       aes(x = reorder(Symptom, Percentage),
           y = Percentage)) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  scale_x_discrete(labels = symptom_labels) +
  labs(
    title = "Symptom Prevalence in SWAN Visit 6",
    x = "Symptom",
    y = "Participants Reporting Symptom (%)"
  ) +
  theme_minimal()
ggsave("symptom_prevalence.png",
       plot = prevalence_plot,
       width = 8,
       height = 5,
       dpi = 300)


# 6. Gower dissimilarity
cluster_data = swan_complete[symptoms]
print(dim(cluster_data))
print(sapply(cluster_data, is.ordered))
gower_dist = daisy(cluster_data, metric= 'gower')
print(round(as.matrix(gower_dist) [1:5, 1:5], 2))

# 7. PAM and silhouette evaluation
k_values = 2:6
print(k_values)
pam_models = lapply(k_values, function(k) {
  pam(gower_dist, k= k, diss= TRUE)
})
silhouette_scores = sapply(pam_models, function(model) {
  model$silinfo$avg.width
  })
print(round(silhouette_scores, 4))
cluster_evaluation = data.frame(
  k = k_values,
  Silhouette = silhouette_scores
)
print(cluster_evaluation)
evaluation_plot <- ggplot(cluster_evaluation,
       aes(x = k, y = Silhouette)) +
  geom_line(colour = "steelblue") +
  geom_point(size = 3, colour = "steelblue") +
  scale_x_continuous(breaks = 2:6) +
  labs(
    title = "Evaluation of PAM Clustering Solutions",
    x = "Number of Clusters (k)",
    y = "Average Silhouette Score"
  ) +
  theme_minimal()
ggsave("cluster_evaluation.png", plot = evaluation_plot, width = 8, height = 5, dpi = 300)

# 8. Select the best solution
best_k = k_values[which.max(silhouette_scores)]
print(best_k)
print(max(silhouette_scores))
best_model <- pam_models[[which.max(silhouette_scores)]]
swan_complete$Cluster = factor(best_model$clustering)
stopifnot(best_k == 2)
print(table(swan_complete$Cluster))
print(round(prop.table(table(swan_complete$Cluster)) * 100, 2))


# 9. Describe the cluster profiles
cluster_profiles <- swan_complete %>%
  group_by(Cluster) %>%
  summarise(
    across(
      all_of(symptoms),
      ~ mean(as.integer(.x) > 1) * 100
    )
  )
print(cluster_profiles, width = Inf)
# Group labels below refer to the original run (cluster 1 = higher).
stopifnot(nrow(cluster_profiles) == 2,
          all(as.numeric(unlist(cluster_profiles[1, symptoms])) >
              as.numeric(unlist(cluster_profiles[2, symptoms]))))
profile_long <- data.frame(
  Cluster = rep(cluster_profiles$Cluster,
                times = length(symptoms)),
  Symptom = rep(symptoms,
                each = nrow(cluster_profiles)),
  Percentage = unlist(cluster_profiles[symptoms],
                      use.names = FALSE)
)
profile_plot <- ggplot(profile_long,
                       aes(x = Symptom,
                           y = Percentage,
                           fill = Cluster)) +
  geom_col(position = "dodge") +
  coord_flip() +
  scale_x_discrete(labels = symptom_labels) +
  scale_fill_manual(
    values = c("1" = "steelblue",
               "2" = "seagreen3"),
    labels = c("1" = "Higher symptom burden",
               "2" = "Lower symptom burden")
  ) +
  labs(
    title = "Symptom Profiles by Cluster",
    x = "Symptom",
    y = "Participants Reporting Symptom (%)",
    fill = "Cluster"
  ) +
  theme_minimal()
print(profile_plot)
ggsave("cluster_profiles.png",
       plot = profile_plot,
       width = 10,
       height = 6,
       dpi = 300)
print(levels(swan_complete$STATUS6))

# 10. Compare natural menopausal stages
swan_natural = swan_complete %>%
  filter(as.integer(STATUS6) %in% 2:5)
print(nrow(swan_natural))
swan_natural = droplevels(swan_natural)
cluster_stage_table = table(
  swan_natural$STATUS6,
  swan_natural$Cluster
  )
print(cluster_stage_table)
print(round(prop.table(cluster_stage_table,
                 margin=1) * 100, 2))

# 11. Chi-square test and effect size
chi_result = chisq.test(cluster_stage_table)
print(chi_result)

print(chi_result$expected)
cramers_v <- sqrt(
  as.numeric(chi_result$statistic) /
    sum(cluster_stage_table)
)
print(round(cramers_v, 3))

# 12. Visualise the stage comparison
stage_plot_data <- as.data.frame(
  prop.table(cluster_stage_table, margin = 1) * 100
)

names(stage_plot_data) <- c(
  "Stage", "Cluster", "Percentage"
)
stage_plot_data$Stage <- factor(
  stage_plot_data$Stage,
  levels = rev(rownames(cluster_stage_table)),
  labels = c(
    "Premenopause",
    "Early perimenopause",
    "Late perimenopause",
    "Natural postmenopause"
  )
)
stage_plot <- ggplot(
  stage_plot_data,
  aes(x = Stage,
      y = Percentage,
      fill = Cluster)
) +
  geom_col(width = 0.7) +
  geom_text(
    aes(label = paste0(round(Percentage, 1), "%")),
    position = position_stack(vjust = 0.5),
    colour = "white",
    size = 3.5
  ) +
  scale_fill_manual(
    values = c("1" = "steelblue",
               "2" = "seagreen3"),
    labels = c("1" = "Higher symptom burden",
               "2" = "Lower symptom burden")
  ) +
  coord_flip() +
  labs(
    title = "Symptom Burden by Menopausal Stage",
    x = NULL,
    y = "Percentage of Participants",
    fill = NULL
  ) +
  theme_minimal() +
  theme(legend.position = "bottom")
print(stage_plot)

ggsave("menopausal_stage_clusters.png",
       plot = stage_plot,
       width = 9,
       height = 5,
       dpi = 300)

# Record R and package versions.
capture.output(sessionInfo(), file = "session_info.txt")

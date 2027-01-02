# Menopausal Symptom Patterns: An Exploratory Analysis of SWAN Visit 6

**Author:** Lackshana Thiruchelvam  
**Date:** December 2026  
**Language:** R

## Background

Women experience considerable variation in symptoms during the menopausal transition. This exploratory project investigates whether symptom-based groups align with menopausal stages, using data from the Study of Women's Health Across the Nation (SWAN).

## Research Question

Can symptom-burden groups be identified using unsupervised machine learning, and how are these groups associated with natural menopausal stages?

## Dataset

- SWAN Visit 6 (2002–2004)
- Source: ICPSR 31181, Version 3
- Original sample: 2,448 participants
- Complete-case sample: 2,144 participants
- Excluded due to missing symptom responses: 304 (12.42%)
- Mean age: 51.99 years (SD = 2.68)
- Eight ordinal symptom variables

The selected symptoms were hot flushes, night sweats, irritability, low mood, joint stiffness, forgetfulness, difficulty falling asleep and nighttime waking.

Six symptoms were rated by the number of days affected in the past two weeks, while the two sleep items were rated by frequency per week. Each variable used a five-category ordinal response scale.

## Methodology

1. Data cleaning and missing data assessment
2. Descriptive statistics and visualisation
3. Gower dissimilarity for ordinal symptom variables
4. Partitioning Around Medoids (PAM) clustering
5. Comparison of two to six clusters using silhouette analysis
6. Cluster profiling
7. Pearson's chi-square test and Cramér's V

Clustering included all 2,144 participants with complete symptom data. Age and menopausal stage were not included as clustering variables.

The menopausal stage comparison was restricted to 1,822 participants across four natural menopausal stages, excluding surgical menopause and unknown or missing menopausal status.

## Results

### Symptom Prevalence

A symptom was considered present when a participant reported any frequency above the lowest response category.

![Symptom prevalence](symptom_prevalence.png)

### Cluster Evaluation

| Number of clusters | Average silhouette score |
|---|---:|
| 2 | 0.2576 |
| 3 | 0.1322 |
| 4 | 0.1355 |
| 5 | 0.1492 |
| 6 | 0.1579 |

![Cluster evaluation](cluster_evaluation.png)

The two-cluster solution achieved the highest average silhouette score among the solutions evaluated. However, the relatively low score indicates weak cluster separation.

### Symptom Profiles

- Cluster 1: Higher symptom burden (n = 889; 41.5%)
- Cluster 2: Lower symptom burden (n = 1,255; 58.5%)

![Symptom profiles](cluster_profiles.png)

All eight symptoms were more prevalent in the higher-burden cluster, with particularly large differences in difficulty falling asleep, night sweats and hot flushes.

### Association with Menopausal Stage

The stage comparison included 1,822 participants across four natural menopausal stages.

| Menopausal stage | Participants | Higher symptom burden |
|---|---:|---:|
| Premenopause | 70 | 18.57% |
| Early perimenopause | 654 | 36.54% |
| Late perimenopause | 218 | 50.00% |
| Natural postmenopause | 880 | 42.73% |

![Menopausal stage comparison](menopausal_stage_clusters.png)

- Pearson's chi-square = 28.20
- Degrees of freedom = 3
- p < .001
- Cramér's V = 0.124

## Interpretation

Menopausal stage was significantly associated with cluster membership, but the association was small. Both symptom-burden groups were present across all four natural menopausal stages.

The findings suggest that menopausal stage alone does not fully distinguish differences in symptom burden. However, the weak cluster separation suggests that the identified groups may represent differences in overall symptom burden rather than distinct clinical phenotypes.

## Limitations

- Cross-sectional analysis of a single SWAN visit
- Complete-case exclusion may introduce selection bias
- Weak cluster separation
- Small premenopausal group (n = 70)
- Symptom and sleep items used different response scales
- No adjustment for age or other potential confounders
- Unweighted analysis, limiting population-level interpretation
- No external validation or cluster stability assessment
- Work-related outcomes were not examined

Future research could examine longitudinal symptom patterns, cluster stability and associations with work functioning and quality of life.

## Reproducibility

I developed this exploratory project while learning clustering in R, with step-by-step guidance from AI assistants.

Required R packages:

- dplyr
- ggplot2
- cluster

Download the R-format dataset from ICPSR, open the analysis script in RStudio, run the script and select the extracted data file when prompted.

The original participant-level dataset is not included in this repository.

## References

Sutton-Tyrrell, K., et al. (2025). Study of Women's Health Across the Nation (SWAN), 2002–2004: Visit 06 Dataset. ICPSR.

https://doi.org/10.3886/ICPSR31181.v3

Harlow, S. D., et al. (2017). It is not just menopause: symptom clustering in the Study of Women's Health Across the Nation. Women's Midlife Health, 3, 2.

https://doi.org/10.1186/s40695-017-0021-y

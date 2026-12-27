# The Sedentary Athlete Paradox

**[View Full Research Report](https://saam-kavusi.github.io/sedentary-athlete-paradox/Report.html)**

Among adults who exercise, do those who sit longer also have larger waist measurements or higher BMI?

I analyzed **2,476 adults** who reported recreational exercise in the 2017–2018 National Health and Nutrition Examination Survey (NHANES). I compared people of similar age, sex and weekly recreational exercise using survey-weighted regression in R.

[View the nine-slide presentation](presentation.pdf) · [Read the annotated analysis](report.Rmd) · [Explore the R script](analysis.R)

## What I found

Each additional hour of reported daily sitting was associated with the following differences after adjustment.

| Outcome | Estimated difference | 95% confidence interval |
| --- | ---: | ---: |
| Waist circumference | +0.48 cm | +0.32 to +0.65 cm |
| BMI | +0.19 kg/m² | +0.12 to +0.25 kg/m² |

Did the association vary with exercise volume? The interaction tests were inconclusive for both waist circumference (p = 0.124) and BMI (p = 0.618). The study cannot rule out a difference across exercise levels.

![Waist circumference by daily sitting time and weekly exercise group](figures/waist.png)

The chart shows unadjusted sample distributions. The estimates in the table account for survey design and covariates. [View the corresponding BMI chart](figures/bmi.png).

## How I built the sample

1. Joined activity, examination and demographic records by participant ID (`SEQN`), starting with 5,856 activity records.
2. Treated refused and unknown responses as missing. Of 5,132 complete records, 2,476 included some recreational exercise.
3. Converted daily sitting minutes to hours. For weekly exercise, I added moderate minutes to twice the vigorous minutes.
4. Used the examination weights, survey strata and primary sampling units in R’s `survey` package. I defined the survey design before selecting the exercise subgroup.

## How sensitive were the estimates?

I reran the models with two separate exclusions. Both are exploratory checks. Values below are estimated differences per additional daily hour of sitting.

| Sample | Adults | Waist (cm) | BMI (kg/m²) |
| --- | ---: | ---: | ---: |
| Main analysis | 2,476 | 0.481 | 0.187 |
| Excluding over 2,000 weekly exercise minutes (moderate equivalent) | 2,428 | 0.485 | 0.189 |
| Excluding over 16 hours of daily sitting | 2,470 | 0.488 | 0.189 |

Both estimates changed by less than 2% in each check. The cross-sectional data cannot establish cause and effect. Sitting and exercise were self-reported, and the models did not adjust for diet, occupation or sleep. Participants reported some recreational exercise, with no requirement to be competitive athletes.

## Reproduce the analysis

Open RStudio in the repository root with R and Pandoc available. Run these commands in the R console.

```r
install.packages(c("haven", "ggplot2", "survey", "knitr", "rmarkdown"))
source("download_data.R")
rmarkdown::render("report.Rmd")
```

Open the resulting `report.html` locally. For an interactive walkthrough, run sections of `analysis.R` in RStudio. The report runs independently of that script.

The download helper skips existing files. You can also place the three original XPT files in a local `data/` folder. These CDC pages describe the variables and provide the source downloads.

- [Physical activity (PAQ_J.xpt)](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/PAQ_J.htm)
- [Body measures (BMX_J.xpt)](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/BMX_J.htm)
- [Demographics and survey design (DEMO_J.xpt)](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/DEMO_J.htm)

Analysis by [Saam Kavusi](https://github.com/saam-kavusi) · Arizona State University

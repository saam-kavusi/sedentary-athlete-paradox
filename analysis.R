# The Sedentary Athlete Paradox
# Does sitting time matter among adults with similar exercise levels?

# Package needed to read our datasets
library(haven)

# Package for creating graphs
library(ggplot2)

# Package for analyzing CDC NHANES survey data
library(survey)

# Importing the three datasets

# Physical activity data
activity <- read_xpt("data/PAQ_J.xpt")

# Body measurements data
body <- read_xpt("data/BMX_J.xpt")

# Demographics data
demographics <- read_xpt("data/DEMO_J.xpt")

# Checking the dimensions of each dataset
dim(activity)
dim(body)
dim(demographics)

# Checking the variable names in each dataset
names(activity)
names(body)
names(demographics)

# Checking if participants do vigorous recreational exercise
summary(activity$PAQ650)

# Checking if participants do moderate recreational exercise
summary(activity$PAQ665)

# Checking how many minutes participants spend sitting each day
summary(activity$PAD680)

# Checking the participants' BMI
summary(body$BMXBMI)

# Checking the participants' waist circumference in cm
summary(body$BMXWAIST)

# Checking the ages of participants
summary(demographics$RIDAGEYR)

# Counting participants who do vigorous recreational exercise
table(activity$PAQ650)

# Counting participants who do moderate recreational exercise
table(activity$PAQ665)

# Counting participants who do both types of recreational exercise
table(activity$PAQ650, activity$PAQ665)


# Making copies of our datasets before cleaning, just in case
activity_clean <- activity
body_clean <- body
demographics_clean <- demographics

# Checking how many participants have a special code for sitting-time responses
table(activity_clean$PAD680 %in% c(7777, 9999))

# Replacing special code sitting-time responses with NA
activity_clean$PAD680[activity_clean$PAD680 %in% c(7777, 9999)] <- NA

# Checking sitting time after cleaning
summary(activity_clean$PAD680)

# Checking how many days participants do vigorous recreational exercise
summary(activity_clean$PAQ655)

# Checking the duration of vigorous recreational exercise
summary(activity_clean$PAD660)

# Checking how many days participants do moderate recreational exercise
summary(activity_clean$PAQ670)

# Checking the duration of moderate recreational exercise
summary(activity_clean$PAD675)

# Checking invalid vigorous exercise days
table(activity_clean$PAQ655 %in% c(77, 99))

# Checking invalid vigorous exercise duration
table(activity_clean$PAD660 %in% c(7777, 9999))

# Checking invalid moderate exercise days
table(activity_clean$PAQ670 %in% c(77, 99))

# Checking invalid moderate exercise duration
table(activity_clean$PAD675 %in% c(7777, 9999))

# Replacing refused and unknown vigorous exercise days with NA
activity_clean$PAQ655[activity_clean$PAQ655 %in% c(77, 99)] <- NA

# Replacing refused and unknown vigorous exercise duration with NA
activity_clean$PAD660[activity_clean$PAD660 %in% c(7777, 9999)] <- NA

# Replacing refused and unknown moderate exercise days with NA
activity_clean$PAQ670[activity_clean$PAQ670 %in% c(77, 99)] <- NA

# Replacing refused and unknown moderate exercise duration with NA
activity_clean$PAD675[activity_clean$PAD675 %in% c(7777, 9999)] <- NA

# Use NA since we dont know actual values
# Checking vigorous exercise days after cleaning
summary(activity_clean$PAQ655)

# Checking vigorous exercise duration after cleaning
summary(activity_clean$PAD660)

# Checking moderate exercise days after cleaning
summary(activity_clean$PAQ670)

# Checking moderate exercise duration after cleaning
summary(activity_clean$PAD675)

# Creating new columns to store weekly recreational exercise minutes
activity_clean$vigorous_weekly <- NA_real_
activity_clean$moderate_weekly <- NA_real_

# Participants reporting no vigorous exercise get zero vigorous minutes
activity_clean$vigorous_weekly[activity_clean$PAQ650 == 2] <- 0

# Participants reporting no moderate exercise get zero moderate minutes
activity_clean$moderate_weekly[activity_clean$PAQ665 == 2] <- 0

# Checking how many zero values we've assigned
table(activity_clean$vigorous_weekly, useNA = "ifany")
table(activity_clean$moderate_weekly, useNA = "ifany")

# Calculating weekly vigorous exercise minutes for participants who exercise

# Calculations of vigorous weekly exercise:
# Weekly exercise minutes = Days per week * Minutes per day
# PAQ655 = Days per week of vigorous exercise
# PAD660 = Minutes per day of vigorous exercise
activity_clean$vigorous_weekly[activity_clean$PAQ650 == 1] <-
  activity_clean$PAQ655[activity_clean$PAQ650 == 1] *
  activity_clean$PAD660[activity_clean$PAQ650 == 1]

# Checking the calculated weekly vigorous exercise minutes
summary(activity_clean$vigorous_weekly)

# Checking how many participants still have missing values
sum(is.na(activity_clean$vigorous_weekly))

# Calculating moderate weekly exercise minutes for participants who exercise

# Weekly exercise minutes = Days per week * Minutes per day
# PAQ670 = Days per week of moderate exercise
# PAD675 = Minutes per day of moderate exercise

activity_clean$moderate_weekly[activity_clean$PAQ665 == 1] <-
  activity_clean$PAQ670[activity_clean$PAQ665 == 1] *
  activity_clean$PAD675[activity_clean$PAQ665 == 1]

# Checking the calculated weekly moderate exercise minutes
summary(activity_clean$moderate_weekly)

# Checking how many participants still have missing values
sum(is.na(activity_clean$moderate_weekly))

# Calculating total weekly exercise in moderate-equivalent minutes

# One minute of vigorous exercise counts as two moderate minutes
# Total = Moderate weekly minutes + (2 * Vigorous weekly minutes)

activity_clean$total_weekly_exercise <-
  activity_clean$moderate_weekly +
  (2 * activity_clean$vigorous_weekly)

# Checking total weekly recreational exercise
summary(activity_clean$total_weekly_exercise)

# Checking how many participants have missing exercise totals
sum(is.na(activity_clean$total_weekly_exercise))

# Checking how many participants report more than zero exercise
sum(activity_clean$total_weekly_exercise > 0, na.rm = TRUE)  

# Checking how many participants have over 2000 moderate-equivalent minutes per
# week to identify any unusually high exercise totals

# moderate-equivalent exercise minutes per week
sum(activity_clean$total_weekly_exercise > 2000, na.rm = TRUE)

# Looking at the highest weekly exercise totals
sort(activity_clean$total_weekly_exercise, decreasing = TRUE)[1:10]

# Checking for duplicate participant IDs in each dataset
sum(duplicated(activity_clean$SEQN))
sum(duplicated(body_clean$SEQN))
sum(duplicated(demographics_clean$SEQN))

# Merging physical activity and body measurement data using participant IDs
project_data <- merge(activity_clean, body_clean,
                      by = "SEQN", all.x = TRUE)

# Adding demographic information to our merged dataset
project_data <- merge(project_data, demographics_clean,
                      by = "SEQN", all.x = TRUE)

# Checking the dimensions of our merged dataset
dim(project_data)

# Checking for duplicate participant IDs after merging
sum(duplicated(project_data$SEQN))

# Checking how many participants are missing our main variables:
# Total weekly exercise
sum(is.na(project_data$total_weekly_exercise))
# Daily sitting time
sum(is.na(project_data$PAD680))
# BMI
sum(is.na(project_data$BMXBMI))
# Waist circumference 
sum(is.na(project_data$BMXWAIST))
# Age
sum(is.na(project_data$RIDAGEYR))
# Gender
sum(is.na(project_data$RIAGENDR))

# Checking how many participants have complete data for our main variables
sum(complete.cases(project_data[, c(
  "total_weekly_exercise",
  "PAD680",
  "BMXBMI",
  "BMXWAIST",
  "RIDAGEYR",
  "RIAGENDR"
)]))

# Checking how many participants exercise and have complete data
sum(
  project_data$total_weekly_exercise > 0 &
    complete.cases(project_data[, c(
      "total_weekly_exercise",
      "PAD680",
      "BMXBMI",
      "BMXWAIST",
      "RIDAGEYR",
      "RIAGENDR"
    )]),
  na.rm = TRUE
)

# Creating a dataset of participants who exercise and have complete data
analysis_data <- project_data[
  project_data$total_weekly_exercise > 0 &
    complete.cases(project_data[, c(
      "total_weekly_exercise",
      "PAD680",
      "BMXBMI",
      "BMXWAIST",
      "RIDAGEYR",
      "RIAGENDR"
    )]),
]

# Checking the number of participants in our analysis dataset
dim(analysis_data)

# Checking the exercise levels in our analysis dataset
summary(analysis_data$total_weekly_exercise)

# Checking the daily sitting time in our analysis dataset
summary(analysis_data$PAD680)

# Checking how many participants are missing survey weights
sum(is.na(analysis_data$WTMEC2YR))

# Checking how many participants are missing survey sampling units
sum(is.na(analysis_data$SDMVPSU))

# Checking how many participants are missing survey strata
sum(is.na(analysis_data$SDMVSTRA))

# Checking the distribution of survey weights
summary(analysis_data$WTMEC2YR)

# Converting daily sitting time from minutes to hours
# Sitting hours = sitting minutes / 60
analysis_data$sitting_hours <- analysis_data$PAD680 / 60

# Checking the converted sitting hours
summary(analysis_data$sitting_hours)

# Creating a histogram to see how sitting time is distributed among participants
# who exercise recreationally. It's an unweighted exploratory histogram to 
# describe our analysis 

ggplot(analysis_data, aes(x = sitting_hours)) +
  geom_histogram(binwidth = 1, fill = "steelblue", color = "black") +
  labs(
    title = "Daily Sitting Time Among Recreational Exercisers",
    x = "Daily Sitting Time (Hours)",
    y = "Number of Participants"
  ) +
  theme_minimal()

# Creating a scatterplot to see the relationship between weekly exercise and 
# daily sitting time among recreational exercisers. Each dot represents 1 
# participant

ggplot(analysis_data, aes(x = total_weekly_exercise, y = sitting_hours)) +
  geom_point(alpha = 0.3, color = "steelblue") +
  labs(
    title = "Weekly Exercise vs. Daily Sitting Time",
    x = "Weekly Exercise (Moderate-Equivalent Minutes)",
    y = "Daily Sitting Time (Hours)"
  ) +
  theme_minimal()

# Creating a second scatterplot focusing on participants with up to 1500
# moderate-equivalent exercise minutes per week to better see the relationship

ggplot(analysis_data, aes(x = total_weekly_exercise, y = sitting_hours)) +
  geom_point(alpha = 0.3, color = "steelblue") +
  coord_cartesian(xlim = c(0, 1500)) +
  labs(
    title = "Weekly Exercise vs. Daily Sitting Time",
    subtitle = "Focused View: 0–1500 Moderate-Equivalent Minutes",
    x = "Weekly Exercise (Moderate-Equivalent Minutes)",
    y = "Daily Sitting Time (Hours)"
  ) +
  theme_minimal()

# Creating exercise groups based on weekly moderate-equivalent minutes
# 1 - 149 = Lower activity
# 150 - 299 = Moderate activity
# 300+ = Higher activity
# This allows us to compare sitting time among participants with
# roughly similar amounts of recreational exercise

analysis_data$exercise_group <- cut(
  analysis_data$total_weekly_exercise,
  breaks = c(0, 150, 300, Inf),
  labels = c("Lower Activity", "Moderate Activity", "Higher Activity"),
  right = FALSE
)

# Creating sitting time groups based on how many hours participants sit daily
# Less than 4 hours = Low sitting
# 4 to less than 8 hours = Moderate sitting
# 8+ hours = High sitting

analysis_data$sitting_group <- cut(
  analysis_data$sitting_hours,
  breaks = c(0, 4, 8, Inf),
  labels = c("Low Sitting", "Moderate Sitting", "High Sitting"),
  right = FALSE
)

# Checking how many participants are in each sitting time group
table(analysis_data$sitting_group)

# Checking how sitting time differs across our three exercise groups
table(analysis_data$exercise_group, analysis_data$sitting_group)

# Creating boxplots to compare waist circumference across sitting time groups
# within each exercise group to see if sitting more is associated with larger
# waists

ggplot(analysis_data, aes(x = sitting_group, y = BMXWAIST)) +
  geom_boxplot(fill = "steelblue", alpha = 0.7) +
  facet_wrap(~ exercise_group) +
  labs(
    title = "Waist Circumference by Sitting Time and Exercise Level",
    x = "Daily Sitting Time Group",
    y = "Waist Circumference (cm)"
  ) +
  theme_minimal()
# Checking how many participants are in each exercise group
table(analysis_data$exercise_group)

# Calculating the median waist circumference for each sitting group within the 
# three recreational exercise groups

aggregate(
  BMXWAIST ~ exercise_group + sitting_group,
  data = analysis_data,
  FUN = median
)

# Calculating the median BMI for each sitting group within the three
# recreational exercise groups to compare body measurements

aggregate(
  BMXBMI ~ exercise_group + sitting_group,
  data = analysis_data,
  FUN = median
)

# Creating boxplots to compare BMI across sitting time groups within each 
# exercise group to see if sitting more is associated with higher BMI

ggplot(analysis_data, aes(x = sitting_group, y = BMXBMI)) +
  geom_boxplot(fill = "steelblue", alpha = 0.7) +
  facet_wrap(~ exercise_group) +
  labs(
    title = "BMI by Sitting Time and Exercise Level",
    x = "Daily Sitting Time Group",
    y = "Body Mass Index (BMI)"
  ) +
  theme_minimal()

# Creating the CDC NHANES survey design using the full dataset to preserve
# the sampling information before selecting our analysis participants

nhanes_design <- svydesign(
  id = ~SDMVPSU,
  strata = ~SDMVSTRA,
  weights = ~WTMEC2YR,
  nest = TRUE,
  data = project_data
)

# Selecting participants who exercise recreationally and have complete data
# while keeping the NHANES survey design information

nhanes_analysis <- subset(
  nhanes_design,
  total_weekly_exercise > 0 &
    !is.na(total_weekly_exercise) &
    !is.na(PAD680) &
    !is.na(BMXBMI) &
    !is.na(BMXWAIST) &
    !is.na(RIDAGEYR) &
    !is.na(RIAGENDR)
)

# Checking how many participants are included in our survey analysis
nrow(nhanes_analysis$variables)

# Creating a survey-weighted regression model to see if daily sitting time is
# associated with waist circumference while accounting for exercise, age, and
# gender

waist_model <- svyglm(
  BMXWAIST ~ I(PAD680 / 60) + total_weekly_exercise + RIDAGEYR +
    factor(RIAGENDR),
  design = nhanes_analysis
)

# Checking the regression results
summary(waist_model)

# Checking the 95% confidence intervals for our waist circumference
# regression model to see the range of plausible coefficient values

confint(waist_model)

# Creating a survey-weighted regression model to see if daily sitting time
# is associated with BMI while accounting for exercise, age, and sex

bmi_model <- svyglm(
  BMXBMI ~ I(PAD680 / 60) + total_weekly_exercise + RIDAGEYR +
    factor(RIAGENDR),
  design = nhanes_analysis
)

# Checking the BMI regression results
summary(bmi_model)

# Checking the 95% confidence intervals for our BMI regression model
confint(bmi_model)

# Creating a survey subset excluding participants reporting over 2000
# moderate-equivalent exercise minutes to check for extreme-value influence

nhanes_limited <- subset(
  nhanes_analysis,
  total_weekly_exercise <= 2000
)

# Checking how many participants remain
nrow(nhanes_limited$variables)

# Running the waist circumference regression again without participants
# reporting over 2000 weekly exercise minutes to see if results change

waist_model_limited <- svyglm(
  BMXWAIST ~ I(PAD680 / 60) + total_weekly_exercise + RIDAGEYR +
    factor(RIAGENDR),
  design = nhanes_limited
)

# Checking the regression results after excluding extreme exercise totals
summary(waist_model_limited)

# Running the BMI regression again without participants reporting over 2000
# weekly exercise minutes to see if our results change

bmi_model_limited <- svyglm(
  BMXBMI ~ I(PAD680 / 60) + total_weekly_exercise + RIDAGEYR +
    factor(RIAGENDR),
  design = nhanes_limited
)

# Checking the BMI regression results after excluding extreme exercise totals
summary(bmi_model_limited)

# Checking if weekly exercise changes the relationship between daily sitting
# time and waist circumference using an interaction term
# Before we added the total weekly exercise this time we are multiplying it.
# We are looking to see if the interaction coefficient is negative which would
# suggest the positie sitting time association becomes smaller as exercise
# increases

waist_interaction <- svyglm(
  BMXWAIST ~ I(PAD680 / 60) * total_weekly_exercise +
    RIDAGEYR + factor(RIAGENDR),
  design = nhanes_analysis
)

# Checking the interaction model results
summary(waist_interaction)

# Checking the 95% confidence intervals for our interaction model
# to see if exercise changes the sitting time association

confint(waist_interaction)

# Checking if weekly exercise changes the relationship between daily sitting
# time and BMI using an interaction term

bmi_interaction <- svyglm(
  BMXBMI ~ I(PAD680 / 60) * total_weekly_exercise +
    RIDAGEYR + factor(RIAGENDR),
  design = nhanes_analysis
)

# Checking the BMI interaction model results
summary(bmi_interaction)

# Checking the 95% confidence intervals for the BMI interaction model
confint(bmi_interaction)

# Checking how many participants report over 16 hours of sitting daily to
# identify unusually high sitting times

sum(analysis_data$sitting_hours > 16)

# Creating a survey subset excluding participants who report over 16 hours
# of sitting daily to see if unusually high sitting times influence our results

nhanes_sitting_limited <- subset(
  nhanes_analysis,
  PAD680 <= 960
)

# Checking how many participants remain
nrow(nhanes_sitting_limited$variables)

# Rerunning the waist circumference regression without participants reporting
# over 16 hours of sitting daily to see if our results change

waist_model_sitting_limited <- svyglm(
  BMXWAIST ~ I(PAD680 / 60) + total_weekly_exercise + RIDAGEYR +
    factor(RIAGENDR),
  design = nhanes_sitting_limited
)

# Checking the regression results after excluding extreme sitting times
summary(waist_model_sitting_limited)

# Rerunning the BMI regression without participants reporting over 16 hours
# of sitting daily to see if unusually high sitting times influence our results

bmi_model_sitting_limited <- svyglm(
  BMXBMI ~ I(PAD680 / 60) + total_weekly_exercise + RIDAGEYR +
    factor(RIAGENDR),
  design = nhanes_sitting_limited
)

# Checking the BMI regression results after excluding extreme sitting times
summary(bmi_model_sitting_limited)

# Creating a residual plot to check for patterns in the waist circumference
# regression errors and see if the linear model is reasonable

plot(
  fitted(waist_model),
  residuals(waist_model),
  xlab = "Predicted Waist Circumference (cm)",
  ylab = "Residuals (cm)",
  main = "Waist Circumference Regression Residuals"
)

# Adding a horizontal reference line at zero
abline(h = 0, col = "red", lty = 2)

# Creating a residual plot to check for patterns in the BMI regression errors
# and see if the linear model is reasonable

plot(
  fitted(bmi_model),
  residuals(bmi_model),
  xlab = "Predicted BMI",
  ylab = "Residuals (BMI Units)",
  main = "BMI Regression Residuals"
)

# Adding a horizontal reference line at zero
abline(h = 0, col = "red", lty = 2)

# Checking if the relationship between sitting time and waist circumference is
# curved instead of following a straight line

waist_quadratic <- svyglm(
  BMXWAIST ~ I(PAD680 / 60) + I((PAD680 / 60)^2) +
    total_weekly_exercise + RIDAGEYR + factor(RIAGENDR),
  design = nhanes_analysis
)

# Checking whether the squared sitting time term is significant
summary(waist_quadratic)

# Checking if the relationship between sitting time and BMI is curved instead of
# following a straight line

bmi_quadratic <- svyglm(
  BMXBMI ~ I(PAD680 / 60) + I((PAD680 / 60)^2) +
    total_weekly_exercise + RIDAGEYR + factor(RIAGENDR),
  design = nhanes_analysis
)

# Checking whether the squared sitting time term is significant
summary(bmi_quadratic)

# Checking the survey design degrees of freedom to verify how much independent
# sampling information is available for our regression tests

degf(nhanes_design)

# Checking the degrees of freedom for our final analysis subset
degf(nhanes_analysis)

# Checking the age range of participants included in our final analysis so we
# can accurately describe our study population

summary(analysis_data$RIDAGEYR)
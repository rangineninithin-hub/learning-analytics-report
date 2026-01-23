

message("04-quiz_analysis.R started")

# Compute learner-level quiz metrics
quiz_lr <- quest_clean %>%
  group_by(run, learner_id) %>%
  summarise(
    n_questions_submitted = sum(!is.na(submitted_at)),
    n_questions_total_rows = n(),
    prop_correct = mean(correct, na.rm = TRUE),
    n_correct_nonmissing = sum(!is.na(correct)),
    .groups = "drop"
  ) %>%
  mutate(
    attempted_quiz = n_questions_total_rows > 0
  )

# Merge with engagement data
analysis_lr <- engagement_lr %>%
  left_join(quiz_lr, by = c("run", "learner_id")) %>%
  mutate(
    attempted_quiz = ifelse(is.na(attempted_quiz), FALSE, attempted_quiz)
  )

# Cache the final analysis dataset
cache("analysis_lr")

message("04-quiz_analysis.R finished. Cached analysis_lr.")
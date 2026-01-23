
message("03-engagement_metrics.R started")

# Compute learner-level engagement metrics
engagement_lr <- step_clean %>%
  group_by(run, learner_id) %>%
  summarise(
    n_steps_visited = n_distinct(step),
    n_steps_completed = sum(!is.na(last_completed_at)),
    max_week_reached = max(week_number, na.rm = TRUE),
    max_step_number_reached = max(step_number, na.rm = TRUE),
    first_visit = min(first_visited_at, na.rm = TRUE),
    last_completion = if (all(is.na(last_completed_at))) {
      as.POSIXct(NA, tz = "UTC")
    } else {
      max(last_completed_at, na.rm = TRUE)
    },
    .groups = "drop"
  ) %>%
  mutate(
    active_span_days = as.numeric(difftime(last_completion, first_visit, units = "days"))
  )

# Summarize metrics by run
run_summary <- engagement_lr %>%
  group_by(run) %>%
  summarise(
    learners_with_activity = n_distinct(learner_id),
    median_steps_visited = median(n_steps_visited, na.rm = TRUE),
    median_steps_completed = median(n_steps_completed, na.rm = TRUE),
    prop_completed_any = mean(n_steps_completed > 0, na.rm = TRUE),
    prop_reached_week2 = mean(max_week_reached >= 2, na.rm = TRUE),
    .groups = "drop"
  )

# Cache results
cache("engagement_lr")
cache("run_summary")

message("03-engagement_metrics.R finished. Cached engagement_lr and run_summary.")
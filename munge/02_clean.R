

message("02_clean.R started")

# Helper function to parse time with multiple formats
parse_time <- function(x) {
  x <- trimws(as.character(x))
  x[x %in% c("", "NA", "N/A", "NULL", "null")] <- NA_character_
  
  tryCatch(
    as.POSIXct(
      x,
      tz = "UTC",
      tryFormats = c(
        "%Y-%m-%d %H:%M:%S",
        "%Y-%m-%dT%H:%M:%S",
        "%Y-%m-%d %H:%M",
        "%Y-%m-%d",
        "%d/%m/%Y %H:%M:%S",
        "%d/%m/%Y %H:%M",
        "%d/%m/%Y"
      )
    ),
    error = function(e) rep(as.POSIXct(NA), length(x))
  )
}

# --- Step activity (Cycle 1 core) ---
step_clean <- step_raw %>%
  mutate(
    week_number = suppressWarnings(as.integer(week_number)),
    step_number = suppressWarnings(as.integer(step_number)),
    first_visited_at = parse_time(first_visited_at),
    last_completed_at = parse_time(last_completed_at)
  )

# --- Question response (Cycle 2 add-on) ---
quest_clean <- quest_raw %>%
  mutate(
    week_number = suppressWarnings(as.integer(week_number)),
    step_number = suppressWarnings(as.integer(step_number)),
    question_number = suppressWarnings(as.integer(question_number)),
    submitted_at = parse_time(submitted_at),
    correct = case_when(
      correct %in% c(TRUE, FALSE) ~ as.logical(correct),
      correct %in% c("TRUE", "FALSE") ~ correct == "TRUE",
      correct %in% c(1, "1") ~ TRUE,
      correct %in% c(0, "0") ~ FALSE,
      TRUE ~ NA
    )
  )

# --- Enrolments ---
enrol_clean <- enrol_raw %>%
  mutate(
    enrolled_at = parse_time(enrolled_at),
    unenrolled_at = parse_time(unenrolled_at),
    fully_participated_at = parse_time(fully_participated_at),
    purchased_statement_at = parse_time(purchased_statement_at)
  )

# Cache cleaned data
cache("step_clean")
cache("quest_clean")
cache("enrol_clean")

message("02_clean.R finished. step_clean exists? ", exists("step_clean"))

# Helper function to read and tag files with run ID
read_with_run <- function(path) {
  run <- sub("^((cyber-security-[0-9]+)_).*", "\\2", basename(path))
  df <- utils::read.csv(path, stringsAsFactors = FALSE)
  df$run <- run
  df
}

# List all matching files
files <- list.files(
  "data",
  pattern = "^cyber-security-[0-9]+_.*\\.csv$",
  full.names = TRUE
)

# Split into categories
step_files  <- files[grepl("_step-activity\\.csv$", files)]
quest_files <- files[grepl("_question-response\\.csv$", files)]
enrol_files <- files[grepl("_enrolments\\.csv$", files)]

# Load and combine
step_raw  <- bind_rows(lapply(step_files,  read_with_run))
quest_raw <- bind_rows(lapply(quest_files, read_with_run))
enrol_raw <- bind_rows(lapply(enrol_files, read_with_run))

# --- Data Cleaning ---
# Remove rows with missing learner_id (common data quality issue)
step_raw  <- step_raw  %>% filter(!is.na(learner_id))
quest_raw <- quest_raw %>% filter(!is.na(learner_id))
enrol_raw <- enrol_raw %>% filter(!is.na(learner_id))

# Cache the cleaned results for use in reports
cache("step_raw")
cache("quest_raw")
cache("enrol_raw")
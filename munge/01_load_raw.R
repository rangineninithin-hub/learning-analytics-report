library(dplyr)
library(stringr)

read_with_run <- function(path) {
  run <- sub("^((cyber-security-[0-9]+)_).*", "\\2", basename(path))
  df <- utils::read.csv(path)
  df$run <- run
  df
}

files <- list.files("data", pattern = "^cyber-security-[0-9]+_.*\\.csv$", full.names = TRUE)

step_files  <- files[grepl("_step-activity\\.csv$", files)]
quest_files <- files[grepl("_question-response\\.csv$", files)]
enrol_files <- files[grepl("_enrolments\\.csv$", files)]

step_raw  <- bind_rows(lapply(step_files,  read_with_run))
quest_raw <- bind_rows(lapply(quest_files, read_with_run))
enrol_raw <- bind_rows(lapply(enrol_files, read_with_run))
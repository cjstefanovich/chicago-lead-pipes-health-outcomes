# Cleans the Chicago Health Atlas community area download.
#
# The raw CSV has a header row followed by 4 rows of metadata (indicator name,
# definition, citation, and a divider). This script skips those rows, converts
# the indicator columns to numbers, and keeps one row per community area.
# save_health_atlas() writes the result to data/clean_data/. This script is
# sourced by clean_project_data.R, and the notebook loads the saved CSV through
# load_cleaned_data.R.
#
# Join key: area_num, which is the Atlas GEOID (community area number 1-77).
# Do not join on tract IDs or on neighborhood names, because the Atlas and the
# City spell some names differently (for example "Loop" and "LOOP").
#
# Source: Chicago Health Atlas / CDPH, downloaded 2026-10-27

# Finds the newest Atlas download in the raw data folder
find_health_atlas_csv = function(dataDir = "../data/raw_data/chicago_health_atlas") {
  files = list.files(dataDir,
                     pattern = "Chicago Health Atlas Data Download.*\\.csv$",
                     full.names = TRUE)
  if (length(files) == 0) {
    stop("No Chicago Health Atlas community-area download found in ", dataDir)
  }
  files[order(file.info(files)$mtime, decreasing = TRUE)][1]
}

read_raw_health_atlas = function(path = NULL, dataDir = "../data/raw_data/chicago_health_atlas") {
  if (is.null(path)) {
    path = find_health_atlas_csv(dataDir)
  }

  # Row 1 holds the column names. Rows 2-5 are the metadata rows, so skip them.
  colNames = names(read.csv(path, nrows = 0, check.names = FALSE,
                            stringsAsFactors = FALSE))
  atlas = read.csv(path, skip = 5, header = FALSE, check.names = FALSE,
                   stringsAsFactors = FALSE)
  names(atlas) = colNames

  atlas$area_num = as.integer(atlas$GEOID)
  atlas$atlas_name = atlas$Name
  atlas$Layer = NULL
  atlas$Name = NULL

  numCols = setdiff(names(atlas), c("area_num", "atlas_name", "GEOID"))
  for (col in numCols) {
    atlas[[col]] = as.numeric(atlas[[col]])
  }

  atlas = atlas[order(atlas$area_num), ]
  rownames(atlas) = NULL

  # Keep area_num first for joins
  firstCols = c("area_num", "atlas_name", "GEOID")
  atlas = atlas[, c(firstCols, setdiff(names(atlas), firstCols))]

  message("Health Atlas: ", nrow(atlas), " community areas from ", basename(path))
  atlas
}

save_health_atlas = function(atlas, cleanDir = "../data/clean_data") {
  dir.create(cleanDir, recursive = TRUE, showWarnings = FALSE)
  path = file.path(cleanDir, "chicago_health_atlas_community.csv")
  write.csv(atlas, path, row.names = FALSE)
  message("Wrote ", path)
  invisible(path)
}

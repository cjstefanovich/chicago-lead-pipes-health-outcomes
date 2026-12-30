# Cleans the ATSDR Environmental Justice Index (EJI) 2024 for Illinois.
#
# The only EJI measure we use is E_HOUAGE, the percent of occupied housing built
# before 1980 (a stand-in for lead paint). This script reads the Illinois file,
# marks the -999 "missing" codes as NA, and keeps the tracts that contain
# service lines. It is sourced by clean_project_data.R.
#
# Grain: EJI is by census tract, but our other data are by community area. Each
# service line takes its tract's E_HOUAGE through the WBEZ geoid, and
# summarize_pipes_by_area() (in prepare_service_lines.R) averages those values
# within each area. The area value is saved as pct_pre1980 in
# community_area_pipe_counts.csv. A tract that spans two areas counts toward
# each area in proportion to its pipes.
#
# Source: ATSDR Environmental Justice Index 2024

# Same helper as in prepare_service_lines.R. It pads 11-digit tract IDs with zeros.
pad_census_geoid = function(x) {
  xnum = suppressWarnings(as.numeric(as.character(x)))
  ifelse(is.na(xnum), NA_character_,
         formatC(xnum, format = "f", digits = 0, width = 11, flag = "0"))
}

read_raw_eji = function(ejiDir = "../data/raw_data/EJI_2024_Illinois_CSV") {
  path = file.path(ejiDir, "EJI_2024_Illinois.csv")
  if (!file.exists(path)) {
    stop("EJI file not found: ", path)
  }

  eji = read.csv(path, stringsAsFactors = FALSE,
                 colClasses = c(STATEFP = "character", COUNTYFP = "character",
                                TRACTCE = "character", GEOID = "character"))
  eji$GEOID = pad_census_geoid(eji$GEOID)

  # EJI uses -999 for missing values
  eji$E_HOUAGE = suppressWarnings(as.numeric(eji$E_HOUAGE))
  eji$E_HOUAGE[eji$E_HOUAGE == -999] = NA_real_
  eji$E_TOTPOP = suppressWarnings(as.numeric(eji$E_TOTPOP))
  eji$E_TOTPOP[eji$E_TOTPOP == -999] = NA_real_

  eji[, c("GEOID", "COUNTYFP", "LOCATION", "E_HOUAGE", "E_TOTPOP")]
}

# Keeps only the tracts that appear in the service line data
save_eji_chicago_tracts = function(eji, geoids, cleanDir = "../data/clean_data") {
  dir.create(cleanDir, recursive = TRUE, showWarnings = FALSE)
  keep = unique(geoids[!is.na(geoids)])
  out = eji[eji$GEOID %in% keep, ]
  path = file.path(cleanDir, "eji_chicago_tracts.csv")
  write.csv(out, path, row.names = FALSE)
  message("Wrote ", path, " (", nrow(out), " Chicago tracts)")
  invisible(path)
}

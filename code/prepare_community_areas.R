# Cleans the City of Chicago community area boundaries.
#
# Reads the portal CSV export (shapes are stored as WKT text in the_geom),
# fixes names and column types, and returns an sf data frame with 77 polygons.
# save_community_areas() writes it to data/clean_data/community_areas.geojson.
# This script is sourced by clean_project_data.R. The notebook loads the saved
# GeoJSON through load_cleaned_data.R and never parses the CSV.
#
# Shapes must come from the City of Chicago file. Do not use the copy inside
# 2025-08-chicago-lead-service-lines-main.
#
# Source: City of Chicago, Boundaries - Community Areas,
# https://data.cityofchicago.org/Facilities-Geographic-Boundaries/Boundaries-Community-Areas-current-/cauq-8yn6

library(sf)

# Finds the newest Boundaries_-_Community_Areas_*.csv in the raw data folder
find_community_area_csv = function(dataDir = "../data/raw_data") {
  files = list.files(dataDir,
                     pattern = "^Boundaries_-_Community_Areas_.*\\.csv$",
                     full.names = TRUE)
  if (length(files) == 0) {
    stop("No Boundaries_-_Community_Areas_*.csv found in ", dataDir)
  }
  files[order(file.info(files)$mtime, decreasing = TRUE)][1]
}

# Parses the City CSV. Used only by the one-time cleaner.
read_raw_community_areas = function(path = NULL, dataDir = "../data/raw_data") {
  if (is.null(path)) {
    path = find_community_area_csv(dataDir)
  }

  # Guard against accidentally reading the WBEZ copy of the shapes
  pathNorm = gsub("\\\\", "/", path)
  if (grepl("chicago-lead-service-lines", pathNorm, ignore.case = TRUE) ||
      grepl("chicago_community_areas", basename(pathNorm), ignore.case = TRUE)) {
    stop("Neighborhood shapes must come from the City of Chicago CSV, ",
         "not the WBEZ investigation files.")
  }

  communities = st_read(
    path,
    options = c("GEOM_POSSIBLE_NAMES=the_geom", "KEEP_GEOM_COLUMNS=NO"),
    quiet = TRUE
  )

  st_crs(communities) = 4326

  # Names: the City file is all caps, so convert and fix the special cases
  communities$area_num = as.integer(communities$AREA_NUMBE)
  communities$community_upper = communities$COMMUNITY
  communities$community = tools::toTitleCase(tolower(communities$community_upper))
  communities$community[communities$community_upper == "OHARE"] = "O'Hare"
  communities$community[communities$community_upper == "LOOP"]  = "Loop"
  communities$community[communities$community_upper == "MCKINLEY PARK"] = "McKinley Park"

  # GeoJSON drivers treat field names as case-insensitive, so drop the City duplicates
  communities$AREA_NUMBE = NULL
  communities$AREA_NUM_1 = NULL
  communities$COMMUNITY = NULL

  # The City file writes numbers with commas, so convert them to numeric
  communities$shape_area = as.numeric(gsub(",", "", communities$SHAPE_AREA))
  communities$shape_len  = as.numeric(gsub(",", "", communities$SHAPE_LEN))
  communities$SHAPE_AREA = NULL
  communities$SHAPE_LEN  = NULL

  nInvalid = sum(!st_is_valid(communities))
  if (nInvalid > 0) {
    communities = st_make_valid(communities)
  }

  message("Community areas: ", nrow(communities),
          " polygons from ", basename(path),
          ". All valid = ", all(st_is_valid(communities)))

  communities
}

save_community_areas = function(communities, cleanDir = "../data/clean_data") {
  dir.create(cleanDir, recursive = TRUE, showWarnings = FALSE)
  path = file.path(cleanDir, "community_areas.geojson")
  if (file.exists(path)) {
    file.remove(path)
  }
  st_write(communities, path, quiet = TRUE)
  message("Wrote ", path)
  invisible(path)
}

# Helper functions that read the cleaned files in data/clean_data/ and join
# them for the notebook. Nothing is recomputed here. The slow steps (parsing
# the City WKT file, joining about 492k points, skipping Atlas metadata rows)
# are done by clean_project_data.R. If a file is missing, run that script first.
#
# Usage from the code folder:
#   source("load_cleaned_data.R")
#   communities = load_community_areas()
#   lines = load_service_lines()
#   pipeByArea = load_pipe_summaries()
#   atlas = load_health_atlas()
#   communities = join_pipe_summaries(communities, pipeByArea)

library(sf)

cleanDirDefault = "../data/clean_data"

# Pipe classes: the codes in the City data, their display names, and the
# colors used on every pipe map. The colors are the Okabe-Ito palette.
# These names must match the ones in prepare_service_lines.R.
statusLabels = c(
  "L"   = "Lead",
  "GRR" = "Galvanized requiring replacement",
  "U"   = "Suspected lead",
  "NL"  = "Not lead"
)

statusColors = c(
  "Lead"                               = "#D55E00",
  "Galvanized requiring replacement"   = "#CC79A7",
  "Suspected lead"                     = "#E69F00",
  "Not lead"                           = "#009E73"
)

# Older clean files used "Unknown (suspected lead)", so map it to the new label.
normalize_status = function(x) {
  x = as.character(x)
  x[x == "Unknown (suspected lead)"] = "Suspected lead"
  factor(x, levels = unname(statusLabels))
}

require_clean_file = function(path) {
  if (!file.exists(path)) {
    stop("Cleaned file not found: ", path, "\n",
         "From the code folder run: source(\"clean_project_data.R\")")
  }
}

# Loaders: one per cleaned file

load_community_areas = function(cleanDir = cleanDirDefault) {
  path = file.path(cleanDir, "community_areas.geojson")
  require_clean_file(path)
  communities = st_read(path, quiet = TRUE)
  communities$area_num = as.integer(communities$area_num)
  if (is.na(st_crs(communities))) {
    st_crs(communities) = 4326
  }
  communities
}

load_service_lines = function(cleanDir = cleanDirDefault) {
  path = file.path(cleanDir, "service_lines_points.csv")
  require_clean_file(path)
  lines = read.csv(path, stringsAsFactors = FALSE)
  lines$Status = normalize_status(lines$Status)
  lines
}

load_pipe_summaries = function(cleanDir = cleanDirDefault) {
  path = file.path(cleanDir, "community_area_pipe_counts.csv")
  require_clean_file(path)
  pipeByArea = read.csv(path, stringsAsFactors = FALSE)
  pipeByArea$ModalStatus = normalize_status(pipeByArea$ModalStatus)

  # Attach how many points matched an area, if the cleaner saved that info
  infoPath = file.path(cleanDir, "join_info.csv")
  if (file.exists(infoPath)) {
    info = read.csv(infoPath, stringsAsFactors = FALSE)
    attr(pipeByArea, "n_unmatched") = info$n_unmatched[1]
    attr(pipeByArea, "n_assigned") = info$n_assigned[1]
  }

  pipeByArea
}

# check.names = FALSE keeps the original Atlas column names (they contain hyphens)
load_health_atlas = function(cleanDir = cleanDirDefault) {
  path = file.path(cleanDir, "chicago_health_atlas_community.csv")
  require_clean_file(path)
  atlas = read.csv(path, check.names = FALSE, stringsAsFactors = FALSE)
  atlas$area_num = as.integer(atlas$area_num)
  atlas
}

load_atlas_clinic_points = function(cleanDir = cleanDirDefault) {
  path = file.path(cleanDir, "atlas_clinic_points.csv")
  require_clean_file(path)
  read.csv(path, stringsAsFactors = FALSE)
}

# GEOID is read as text so leading zeros are kept
load_eji_tracts = function(cleanDir = cleanDirDefault) {
  path = file.path(cleanDir, "eji_chicago_tracts.csv")
  require_clean_file(path)
  read.csv(path, stringsAsFactors = FALSE,
           colClasses = c(GEOID = "character", COUNTYFP = "character"))
}

# Equal-area hex tiles are stored in WGS84. Reproject to EPSG:3435 for hex maps.
load_community_hex_tiles = function(cleanDir = cleanDirDefault) {
  path = file.path(cleanDir, "chicago_community_hex_tiles.geojson")
  require_clean_file(path)
  hex = st_read(path, quiet = TRUE)
  hex$area_num = as.integer(hex$area_num)
  if (is.na(st_crs(hex))) {
    st_crs(hex) = 4326
  }
  hex
}

# Join helpers. All of them match rows on area_num.

# Copy the pipe summary columns onto the community polygons
join_pipe_summaries = function(communities, pipeByArea) {
  keep = setdiff(names(pipeByArea), c("area_num", "community", "community_upper"))
  for (nm in keep) {
    communities[[nm]] = pipeByArea[[nm]][match(communities$area_num, pipeByArea$area_num)]
  }
  communities
}

# Add the Atlas columns to the pipe summary table (a plain data frame, no shapes)
join_health_atlas = function(pipeByArea, atlas) {
  dropAtlas = intersect(c("community", "community_upper"), names(atlas))
  atlasKeep = atlas[, setdiff(names(atlas), dropAtlas), drop = FALSE]
  merge(pipeByArea, atlasKeep, by = "area_num", all.x = TRUE)
}

# Copy the Atlas columns onto the community polygons
join_health_to_communities = function(communities, atlas) {
  skip = c("area_num", "atlas_name", "GEOID", "Longitude", "Latitude", "Population")
  keep = setdiff(names(atlas), skip)
  for (nm in keep) {
    communities[[nm]] = atlas[[nm]][match(communities$area_num, atlas$area_num)]
  }
  communities
}

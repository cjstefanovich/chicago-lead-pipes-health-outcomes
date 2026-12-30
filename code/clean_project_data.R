# Builds every cleaned data file in data/clean_data/ from the raw downloads.
#
# This is the one script to run before the notebook. It calls the
# prepare_*.R scripts, which hold the actual cleaning steps, then saves the
# results. Run it once, and again only if a raw file in data/raw_data/ changes.
# The notebook reads the cleaned files through load_cleaned_data.R, so it does
# not repeat this work.
#
# Run from the code folder:
#   source("clean_project_data.R")
# or from a terminal:
#   Rscript clean_project_data.R

cleanDir = "../data/clean_data"
dir.create(cleanDir, recursive = TRUE, showWarnings = FALSE)

source("prepare_community_areas.R")
source("prepare_service_lines.R")
source("prepare_health_atlas.R")
source("prepare_atlas_points.R")
source("prepare_eji.R")
source("prepare_hex_tiles.R")

# Neighborhood boundaries (City of Chicago)
communities = read_raw_community_areas()
save_community_areas(communities, cleanDir)

# Service line points, then Environmental Justice Index tracts
lines = read_raw_service_lines()
save_service_lines(lines, cleanDir)

eji = read_raw_eji()
save_eji_chicago_tracts(eji, lines$geoid, cleanDir)

# One row per community area with pipe counts, percents, and housing age
pipeByArea = summarize_pipes_by_area(lines, communities, eji)
save_pipe_summaries(pipeByArea, cleanDir)

# Chicago Health Atlas table, plus clinic counts per area from the point layers
atlas = read_raw_health_atlas()
clinicPts = read_raw_atlas_points()
save_atlas_points(clinicPts, cleanDir)
clinicByArea = summarize_atlas_points_by_area(clinicPts, communities)
save_atlas_point_summaries(clinicByArea, cleanDir)
atlas$n_wic = clinicByArea$n_wic[match(atlas$area_num, clinicByArea$area_num)]
atlas$n_fqhc_pts = clinicByArea$n_fqhc_pts[match(atlas$area_num, clinicByArea$area_num)]
save_health_atlas(atlas, cleanDir)

# Equal-area hex tiles for the hex maps (also saved as GeoJSON)
hexTiles = build_community_hex_tiles(communities)
hexPath = save_community_hex_tiles(hexTiles, cleanDir)
message("Wrote hex tiles: ", normalizePath(hexPath, winslash = "/"))

message("Cleaning complete. Files in ", normalizePath(cleanDir, winslash = "/"))

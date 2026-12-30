# Cleans the Chicago Health Atlas clinic locations (WIC offices and FQHCs).
#
# These are separate map layers, not columns in the Atlas community area CSV.
# This script reads the two point files, drops rows with no coordinates,
# assigns each clinic to a City community area, and counts clinics per area.
# It is sourced by clean_project_data.R, and the counts are added to the Atlas
# table there (n_wic and n_fqhc_pts).
#
# Source: Chicago Health Atlas / CDPH (wic_offices_2023.csv, fqhc_locations.csv)

library(sf)

# Reads one point file, tags it with its type, and drops rows without coordinates
read_atlas_point_csv = function(path, kind) {
  pts = read.csv(path, stringsAsFactors = FALSE)
  pts$kind = kind
  pts$lat = as.numeric(pts$lat)
  pts$long = as.numeric(pts$long)
  pts = pts[!is.na(pts$lat) & !is.na(pts$long), ]
  pts
}

read_raw_atlas_points = function(dataDir = "../data/raw_data/chicago_health_atlas") {
  wicPath = file.path(dataDir, "wic_offices_2023.csv")
  fqhcPath = file.path(dataDir, "fqhc_locations.csv")
  if (!file.exists(wicPath) || !file.exists(fqhcPath)) {
    stop("Atlas point CSVs not found in ", dataDir, "\n",
         "Expected wic_offices_2023.csv and fqhc_locations.csv")
  }
  wic = read_atlas_point_csv(wicPath, "WIC office")
  fqhc = read_atlas_point_csv(fqhcPath, "FQHC")
  rbind(wic, fqhc)
}

save_atlas_points = function(pts, cleanDir = "../data/clean_data") {
  dir.create(cleanDir, recursive = TRUE, showWarnings = FALSE)
  path = file.path(cleanDir, "atlas_clinic_points.csv")
  write.csv(pts, path, row.names = FALSE)
  message("Wrote ", path, " (", nrow(pts), " points)")
  invisible(path)
}

# Assigns each clinic to the community area that contains it. A point on a
# shared border keeps its first match, and a point outside the city gets NA.
summarize_atlas_points_by_area = function(pts, communities) {
  ptsSf = st_as_sf(pts, coords = c("long", "lat"), crs = 4326, remove = FALSE)
  if (st_crs(communities) != st_crs(ptsSf)) {
    ptsSf = st_transform(ptsSf, st_crs(communities))
  }

  hit = st_intersects(ptsSf, communities)
  nHit = vapply(hit, length, integer(1))
  if (any(nHit > 1)) {
    hit[nHit > 1] = lapply(hit[nHit > 1], function(i) i[1])
  }

  pts$area_num = NA_integer_
  pts$community = NA_character_
  assigned = nHit >= 1
  first = vapply(hit[assigned], function(i) i[1], integer(1))
  pts$area_num[assigned] = communities$area_num[first]
  pts$community[assigned] = communities$community[first]

  # Count clinics per area. Using factor levels keeps areas with zero clinics in the table.
  areas = communities$area_num
  n_wic = as.integer(table(factor(pts$area_num[pts$kind == "WIC office"],
                                  levels = areas)))
  n_fqhc = as.integer(table(factor(pts$area_num[pts$kind == "FQHC"],
                                   levels = areas)))
  byArea = data.frame(
    area_num = areas,
    community = communities$community,
    n_wic = n_wic,
    n_fqhc_pts = n_fqhc,
    stringsAsFactors = FALSE
  )

  attr(byArea, "n_unmatched") = sum(!assigned)
  attr(byArea, "n_assigned") = sum(assigned)
  message("Atlas clinics: ", sum(assigned), " assigned, ",
          sum(!assigned), " outside City polygons")
  byArea
}

save_atlas_point_summaries = function(byArea, cleanDir = "../data/clean_data") {
  dir.create(cleanDir, recursive = TRUE, showWarnings = FALSE)
  path = file.path(cleanDir, "community_area_clinic_counts.csv")
  write.csv(byArea, path, row.names = FALSE)
  message("Wrote ", path)
  invisible(path)
}

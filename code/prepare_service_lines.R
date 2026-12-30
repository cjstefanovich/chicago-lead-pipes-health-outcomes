# Cleans the geocoded service line points and counts them by community area.
#
# Step 1 (read_raw_service_lines): read the two WBEZ/ICN point files and label
# each line as Lead, Galvanized requiring replacement, Suspected lead, or Not lead.
# Step 2 (summarize_pipes_by_area): place each point in a City community area
# and return one row per area with counts, percents, the most common class,
# and the average share of housing built before 1980 (from the EJI tracts).
# This script is sourced by clean_project_data.R. The notebook loads the saved
# files through load_cleaned_data.R and does not repeat the spatial join.
#
# Columns kept from the WBEZ/ICN processed files:
#   classification_for_entire_service_line  (City 2025 inventory)
#   lat, long                               (ICN/WBEZ geocoding)
#   geoid                                   (census tract, used only to attach
#                                           EJI E_HOUAGE, then dropped from the
#                                           saved point file)
#
# Sources:
#   City of Chicago, 2025 Water Service Line Inventory
#   Aldhous (Inside Climate News) and Qin (WBEZ) geocoding

library(sf)

# Tract GEOIDs have 11 digits, which do not fit in a 32-bit integer, so they
# are handled as text and padded with leading zeros.
pad_census_geoid = function(x) {
  xnum = suppressWarnings(as.numeric(as.character(x)))
  ifelse(is.na(xnum), NA_character_,
         formatC(xnum, format = "f", digits = 0, width = 11, flag = "0"))
}

# Same labels and colors as in load_cleaned_data.R. Change both files together.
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

read_raw_service_lines = function(pipeDir = "../data/raw_data/2025-08-chicago-lead-service-lines-main/processed_data") {
  keepCols = c("classification_for_entire_service_line", "lat", "long", "geoid")
  sl1 = read.csv(file.path(pipeDir, "service_lines1.csv"), stringsAsFactors = FALSE,
                 colClasses = c(geoid = "character"))[, keepCols]
  sl2 = read.csv(file.path(pipeDir, "service_lines2.csv"), stringsAsFactors = FALSE,
                 colClasses = c(geoid = "character"))[, keepCols]
  lines = rbind(sl1, sl2)
  lines$geoid = pad_census_geoid(lines$geoid)

  # Stop if the data ever contains a classification code we have not labeled
  unknown = setdiff(unique(lines$classification_for_entire_service_line), names(statusLabels))
  if (length(unknown) > 0) {
    stop("Unexpected classification codes: ", paste(unknown, collapse = ", "))
  }

  lines$Status = factor(statusLabels[lines$classification_for_entire_service_line],
                        levels = unname(statusLabels))
  lines
}

# Spatially joins each point to a City community area and returns one row per area.
# If eji is supplied, each point gets its tract's E_HOUAGE (percent of occupied
# housing built before 1980). The area value, pct_pre1980, is the average of
# those tract values across the area's pipes, so tracts with more pipes count more.
summarize_pipes_by_area = function(lines, communities, eji = NULL) {
  if (!"Status" %in% names(lines)) {
    lines$Status = factor(statusLabels[lines$classification_for_entire_service_line],
                          levels = unname(statusLabels))
  }

  linePts = st_as_sf(lines, coords = c("long", "lat"), crs = 4326, remove = FALSE)
  linePts$row_id = seq_len(nrow(linePts))

  # A point on a shared border can match two areas, so keep the first match only
  joined = st_join(linePts, communities[, "area_num"], join = st_intersects)
  joined = joined[!duplicated(joined$row_id), ]

  # Points outside every polygon are counted but left out of the area totals
  nUnmatched = sum(is.na(joined$area_num))
  inside = st_drop_geometry(joined)
  inside = inside[!is.na(inside$area_num), ]
  inside$class = factor(inside$classification_for_entire_service_line,
                        levels = c("L", "GRR", "U", "NL"))

  if (!is.null(eji) && "geoid" %in% names(inside)) {
    inside$houage = eji$E_HOUAGE[match(inside$geoid, eji$GEOID)]
  }

  # Counts of each class per area (n_*), then percents of the area's total (pct_*).
  # pct_LU is lead plus suspected lead. pct_LGRRU also adds galvanized.
  tab = as.data.frame.matrix(xtabs(~ area_num + class, data = inside))
  tab$area_num = as.integer(rownames(tab))
  tab$n_L   = as.integer(tab$L)
  tab$n_GRR = as.integer(tab$GRR)
  tab$n_U   = as.integer(tab$U)
  tab$n_NL  = as.integer(tab$NL)
  tab$L = NULL
  tab$GRR = NULL
  tab$U = NULL
  tab$NL = NULL
  tab$n = tab$n_L + tab$n_GRR + tab$n_U + tab$n_NL

  tab$pct_L     = 100 * tab$n_L   / tab$n
  tab$pct_GRR   = 100 * tab$n_GRR / tab$n
  tab$pct_U     = 100 * tab$n_U   / tab$n
  tab$pct_NL    = 100 * tab$n_NL  / tab$n
  tab$pct_LU    = 100 * (tab$n_L + tab$n_U) / tab$n
  tab$pct_LGRRU = 100 * (tab$n_L + tab$n_GRR + tab$n_U) / tab$n

  # Housing age: average E_HOUAGE per area, and how many pipes had a value
  nHouagePts = NA_integer_
  nNoHouage = NA_integer_
  if ("houage" %in% names(inside)) {
    hou = aggregate(houage ~ area_num, data = inside,
                    FUN = function(z) mean(z, na.rm = TRUE))
    names(hou)[2] = "pct_pre1980"
    hou$pct_pre1980[!is.finite(hou$pct_pre1980)] = NA_real_
    nHou = aggregate(houage ~ area_num, data = inside,
                     FUN = function(z) sum(!is.na(z)))
    names(nHou)[2] = "n_houage"
    tab = merge(tab, hou, by = "area_num", all.x = TRUE)
    tab = merge(tab, nHou, by = "area_num", all.x = TRUE)
    nHouagePts = sum(!is.na(inside$houage))
    nNoHouage = sum(is.na(inside$houage))
    message("E_HOUAGE on ", nHouagePts, " assigned pipes. ",
            nNoHouage, " assigned pipes had no tract housing-age value.")
  }

  # Most common class in each area (ties go to the first class in the order L, GRR, U, NL)
  countMat = as.matrix(tab[, c("n_L", "n_GRR", "n_U", "n_NL")])
  colnames(countMat) = unname(statusLabels)
  tab$ModalStatus = factor(colnames(countMat)[max.col(countMat, ties.method = "first")],
                           levels = unname(statusLabels))

  # Merge onto the full list of 77 areas so an area with no pipes still gets a row of zeros
  allAreas = data.frame(
    area_num = communities$area_num,
    community = communities$community,
    community_upper = communities$community_upper,
    stringsAsFactors = FALSE
  )
  tab = merge(allAreas, tab, by = "area_num", all.x = TRUE)

  countCols = c("n_L", "n_GRR", "n_U", "n_NL", "n")
  if ("n_houage" %in% names(tab)) {
    countCols = c(countCols, "n_houage")
  }
  for (col in countCols) {
    tab[[col]][is.na(tab[[col]])] = 0L
  }

  tab = tab[order(tab$area_num), ]
  rownames(tab) = NULL
  attr(tab, "n_unmatched") = nUnmatched
  attr(tab, "n_houage") = nHouagePts
  attr(tab, "n_no_houage") = nNoHouage

  message("Assigned ", sum(tab$n), " service lines to ",
          sum(tab$n > 0), " community areas. ",
          nUnmatched, " points fell outside the City polygons.")

  tab
}

# Saves the points without geoid, since the tract is no longer needed
save_service_lines = function(lines, cleanDir = "../data/clean_data") {
  dir.create(cleanDir, recursive = TRUE, showWarnings = FALSE)
  path = file.path(cleanDir, "service_lines_points.csv")
  keep = c("classification_for_entire_service_line", "lat", "long", "Status")
  out = lines[, keep]
  out$Status = as.character(out$Status)
  write.csv(out, path, row.names = FALSE)
  message("Wrote ", path, " (", nrow(out), " rows)")
  invisible(path)
}

# Saves the area table, plus join_info.csv (how many points matched, for checking)
save_pipe_summaries = function(pipeByArea, cleanDir = "../data/clean_data") {
  dir.create(cleanDir, recursive = TRUE, showWarnings = FALSE)
  path = file.path(cleanDir, "community_area_pipe_counts.csv")
  write.csv(pipeByArea, path, row.names = FALSE)
  message("Wrote ", path)

  infoPath = file.path(cleanDir, "join_info.csv")
  nUnmatched = attr(pipeByArea, "n_unmatched")
  if (is.null(nUnmatched)) {
    nUnmatched = NA_integer_
  }
  info = data.frame(
    n_assigned = sum(pipeByArea$n),
    n_unmatched = nUnmatched,
    n_areas = nrow(pipeByArea),
    n_houage = ifelse(is.null(attr(pipeByArea, "n_houage")),
                      NA_integer_, attr(pipeByArea, "n_houage")),
    n_no_houage = ifelse(is.null(attr(pipeByArea, "n_no_houage")),
                         NA_integer_, attr(pipeByArea, "n_no_houage"))
  )
  write.csv(info, infoPath, row.names = FALSE)
  message("Wrote ", infoPath)
  invisible(path)
}

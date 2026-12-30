# Builds one equal-sized hexagon per community area, for the hex maps.
#
# Steps: lay a hex grid over the city, keep the 77 hexes that cover the most
# city area, then match each community area to one hex so that total distance
# between each area's center and its hex center is small. The result keeps the
# rough shape of the city while giving small areas (like Fuller Park) the same
# visual weight as large ones (like O'Hare).
# This script is sourced by clean_project_data.R, and the notebook loads the
# saved GeoJSON through load_cleaned_data.R.
#
# The file is saved in WGS84 (EPSG:4326). The notebook reprojects it to
# EPSG:3435 when drawing hex maps.

library(sf)

build_community_hex_tiles = function(communities) {
  commsProj = st_transform(communities, 3435)
  cityPoly = st_union(st_geometry(commsProj))

  # Hex size is chosen so the city is covered by roughly 77 hexes
  cell = sqrt(as.numeric(st_area(cityPoly)) / 77)
  hexes = st_make_grid(cityPoly, cellsize = cell * 0.95, square = FALSE)
  hexes = hexes[lengths(st_intersects(hexes, cityPoly)) > 0]

  # Keep the 77 hexes with the largest overlap with the city
  ov = vapply(seq_along(hexes), function(i) {
    inter = suppressWarnings(st_intersection(hexes[i], cityPoly))
    if (length(inter) == 0) 0 else as.numeric(st_area(inter))
  }, numeric(1))
  hexes = hexes[order(ov, decreasing = TRUE)[1:77]]

  # Distance from every community area center (rows) to every hex center (columns)
  cents = st_centroid(st_geometry(commsProj))
  hcents = st_centroid(hexes)
  dmat = matrix(as.numeric(st_distance(cents, hcents)),
                nrow = length(cents), ncol = length(hcents))

  # Match areas to hexes. First pair the closest remaining area and hex, over and
  # over (wh[i] is the hex given to area i). Then swap pairs while that shortens
  # the total distance.
  usedR = rep(FALSE, nrow(dmat))
  usedC = rep(FALSE, ncol(dmat))
  wh = rep(NA_integer_, nrow(dmat))
  ord = order(dmat)
  nR = nrow(dmat)
  for (k in ord) {
    i = ((k - 1) %% nR) + 1
    j = ((k - 1) %/% nR) + 1
    if (!usedR[i] && !usedC[j]) {
      wh[i] = j
      usedR[i] = TRUE
      usedC[j] = TRUE
    }
    if (all(usedR)) {
      break
    }
  }

  nHex = length(wh)
  for (r in 1:8) {
    swapped = FALSE
    for (i in 1:(nHex - 1)) {
      for (j in (i + 1):nHex) {
        old = dmat[i, wh[i]] + dmat[j, wh[j]]
        new = dmat[i, wh[j]] + dmat[j, wh[i]]
        if (new + 1e-6 < old) {
          tmp = wh[i]
          wh[i] = wh[j]
          wh[j] = tmp
          swapped = TRUE
        }
      }
    }
    if (!swapped) {
      break
    }
  }

  # Reuse the community table, but replace each polygon with its assigned hex
  hexSf = communities[, c("area_num", "community")]
  st_geometry(hexSf) = st_transform(hexes[wh], 4326)
  hexSf
}

save_community_hex_tiles = function(hexSf, cleanDir = "../data/clean_data") {
  path = file.path(cleanDir, "chicago_community_hex_tiles.geojson")
  if (file.exists(path)) {
    unlink(path)
  }
  st_write(hexSf, path, driver = "GeoJSON", quiet = TRUE)
  path
}

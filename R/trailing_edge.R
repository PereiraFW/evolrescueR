
trailing_edge <- function(binary_T0, binary_T1, save_rasters = FALSE,
                          plot_rasters = TRUE, out_dir = NULL) {

   if (missing(binary_T0)) {
    stop("Argument 'binary_T0' must be defined.")
   }
  if (missing(binary_T1)) {
    stop("Argument 'binary_T1' must be defined.")
  }
   if (!inherits(binary_T0, "SpatRaster")) {
    stop("Argument 'binary_T' must be a 'SpatRaster'.")
   }
   if (!inherits(binary_T1, "SpatRaster")) {
    stop("Argument 'binary_T1' must be a 'SpatRaster'.")
   }
    if (save_rasters) {

    if (is.null(out_dir)) {
      stop("Argument 'out_dir' must be defined when save_rasters = TRUE.")
    }

    if (!dir.exists(out_dir)) {
      dir.create(out_dir, recursive = TRUE)
    }
  }

  # Total range (binary suitable in T0 and/or T1)
  totalRange_T1 <- binary_T0
  values(totalRange_T1) <- 0
  totalRange_T1 <- terra::ifel((binary_T0 == 1) | (binary_T1 == 1), 1, 0)

  # trailing edge in T1 (predicted losses in binary suitable range)
  trailingEdge <- binary_T0
  values(trailingEdge) <- 0
  trailingEdge <- terra::ifel(binary_T0 == 1 & binary_T1 == 0, 1, 0)

  # compute changes
  changes <- binary_T0 + (binary_T1 * 2) # 1: loss, 2: gain, 3: stable

  areas_T1 <- terra::expanse(changes, byValue = TRUE, unit = "km")
  areas_T1 <- areas_T1[-1,] # remove 0s

  perc <- 0

  for (i in areas_T1$value) {
    perc[i] <- (areas_T1$area[i] / sum(areas_T1$area[c(1,3)])) * 100
  }
  areas_T1$perc <- perc
  areas_T1$layer <- c("loss", "gain", "stable")

  # save rasters if TRUE
  if (save_rasters) {

    terra::writeRaster(
      changes,
      filename = file.path(out_dir, "changes.tif"),
      overwrite = TRUE
    )

    terra::writeRaster(
      trailingEdge,
      filename = file.path(out_dir, "trailing_edge.tif"),
      overwrite = TRUE
    )
  }

  # plot rasters if TRUE
  if (plot_rasters) {

    oldpar <- par(no.readonly = TRUE)
    on.exit(par(oldpar))

    par(mfrow = c(1, 2))

    terra::plot(changes,
                main = "Range Changes")

    terra::plot(trailingEdge,
                main = "Trailing Edge")
  }

  return(list(
    summary = areas_T1,
    changes_raster = changes,
    trailing_edge_raster = trailingEdge
  ))

}

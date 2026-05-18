#' function for prepare data for evolutionary rescue
#'
#' @param
#'
#' @export

data_evolResc <- function(occ, x, y, var_T0, var_T1, suitability_T0, suitability_T1, binary_T0, binary_T1, write_file = FALSE, out_dir = NULL, seed = 21) {


  if (!inherits(occ, "data.frame")) {
    stop("Argument 'occ' must be a 'data.frame'.")
  }
  if (!x %in% colnames(occ) | !y %in% colnames(occ)) {
    stop("'x' and/or 'y' are not column names in 'occ'.")
  }
  if (!inherits(var_T0, "SpatRaster")) {
    stop("Argument 'var_T0' must be a 'SpatRaster'.")
  }
   if (!inherits(var_T1, "SpatRaster")) {
    stop("Argument 'var_T1' must be a 'SpatRaster'.")
  }
   if (!inherits(suitability_T0, "SpatRaster")) {
    stop("Argument 'suitability_T0' must be a 'SpatRaster'.")
   }
   if (!inherits(suitability_T1, "SpatRaster")) {
    stop("Argument 'suitability_T0' must be a 'SpatRaster'.")
   }
   if (!inherits(binary_T0, "SpatRaster")) {
    stop("Argument 'binary_T0' must be a 'SpatRaster'.")
   }
   if (!inherits(binary_T1, "SpatRaster")) {
    stop("Argument 'binary_T1' must be a 'SpatRaster'.")
   }

  if (write_file) {

    if (is.null(out_dir)) {
      stop("Argument 'out_dir' must be defined when write_file = TRUE.")
    }

    if (!dir.exists(out_dir)) {
      dir.create(out_dir, recursive = TRUE)
    }
  }

  # Vectorize occurrences
  occ_vec <- terra::vect(occ, geom = c(x, y), crs = crs(var_T0))

  # Rasterize presences
  pres_rast <- terra::rasterize(occ_vec,
                                var_T0, # template raster
                                field = 1, # presences,
                                background = 0 # absences
                                )

  # stack rasters
  stack <- c(pres_rast, var_T0, var_T1, suitability_T0, suitability_T1, binary_T0, binary_T1)

  data <- as.data.frame(stack, xy = TRUE)
  colnames(data) <- c("x", "y", "presence", "var_T0", "var_T1", "suitability_T0", "suitability_T1", "binary_T0", "binary_T1")

  data <- as.matrix(data)


  if(write_file){
    saveRDS(data, paste0(out_dir, "data_evolResc.RDS"))
  }

  return(data)

}



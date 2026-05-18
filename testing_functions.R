#



# Required packages
library(terra)
library(adegenet)
library(spdep)
library(spatialreg)
#install.packages("pkgnet") # to check dependencies in packages
# pkgnet::CreatePackageReport("spdep")

# Open cleaned occurrences (one per-pixel) used in ENM
occ <-read.csv("example/occ_clean.csv")

# Open accessible area (M) - all variables will be masked to M, as we're interested in losses
M <- vect("example/accessible_area_M.shp")

# Open variables
bio1_T0 <- rast("example/bio1.tif")
bio1_T1 <- rast("example/bio1_585.tif")
bio1_T1 <- crop(bio1_T1, M, mask = T)

suitability_T0 <- rast("example/General_consensus_mean.tif")
suitability_T0 <- crop(suitability_T0, M, mask = T)
suitability_T1 <- rast("example/General_consensus.tif")
suitability_T1 <- crop(suitability_T1$mean, M, mask = T)

Go_cur <- rast("example/G_o_cur.tif")
Go_cur <- crop(Go_cur, M, mask = T)
curr_bin <- bio1_T0
values(curr_bin) <- 0
curr_bin[!is.na(Go_cur)] <- 1
curr_bin <- crop(curr_bin, M, mask = T)

bin_fut <- rast("example/Summary_changes.tif")
bin_fut <- crop(bin_fut$`Future_2081-2100_ssp585`, M, mask = T)

rcl <- matrix(c(
  1, 0, # 0 is stable unsuitable
  2, 1, # 1 is gain
  3, 1,
  4, 1,
  5, 1,
  6, 0, # 0 is loss
  7, 0,
  8, 0,
  9, 0,
  10,0,
  11, 1 # 3 is suitable stable
), ncol = 2, byrow = TRUE)

bin_fut <- classify(
  bin_fut,
  rcl = rcl,
  others = NULL  # keep all other values unchanged
)

# agrregate
fact <- 0.5 / (2.5/60)   # 2.5 arcmin = 2.5/60 degree
fact

bio1_T0 <- aggregate(bio1_T0, fact = fact, fun = mean)
bio1_T1 <- aggregate(bio1_T1, fact = fact, fun = mean)
suitability_T0 <- aggregate(suitability_T0, fact = fact, fun = mean)
suitability_T1 <- aggregate(suitability_T1, fact = fact, fun = mean)
curr_bin <- aggregate(curr_bin, fact = fact, fun = max)
bin_fut <- aggregate(bin_fut, fact = fact, fun = max)

# test function

data <- data_evolResc(occ = occ, x = "decimalLongitude", y = "decimalLatitude",
                      var_T0 = bio1_T0 , var_T1 = bio1_T1, suitability_T0 =
                      suitability_T0, suitability_T1 = suitability_T1,
                      binary_T0 = curr_bin , binary_T1 = bin_fut, write_file = TRUE,
                      out_dir = "outputs/")

data <- readRDS("outputs/data_evolResc.RDS")


# trailing edge

trailing <- trailing_edge(binary_T0 = curr_bin, binary_T1 = bin_fut,
                          save_rasters = TRUE, out_dir = "outputs/")

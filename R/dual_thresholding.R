#' @name dual_thresholding
#' @aliases dual_thresholding
#' @title Classify  a single-channel fisheye image using a dual thresholding, and return a binary fisheye image of canopy (0) and gap (1) pixels
#' @param img SpatRaster. A single layer imported using the [terra::rast()] functionality.
#'
#' @returns A binary single-layer image (SpatRaster)
#' @importFrom terra rast nlyr ext values classify merge plot metags
#' @importFrom graphics hist
#'
#' @description Dual thresholding method proposed by Macfarlane 2011 \doi{https://doi.org/10.1016/j.agrformet.2011.01.019}, modified.
#'
#' @export

dual_thresholding <- function(img) {
  
  if (terra::nlyr(img) > 1) {
    stop("img must be a single-layer raster")
  }
  
  bins=255
  
  vals <- terra::values(img)
  vals <- vals[!is.na(vals)]
  
  if (length(vals) == 0) {
    stop("Image contains only NA values")
  }
  
  vmin <- min(vals, na.rm=T)
  vmax <- max(vals, na.rm=T)
  
  if (vmin == vmax) {
    stop("Image has no dynamic range")
  }
  
  h <- hist(
    vals,
    breaks = seq(vmin, vmax, length.out = 255),
    plot = FALSE
  )
  
  counts <- h$counts
  breaks <- h$breaks
  N <- length(counts)
  
  ## ------------------------------------------------------
  ## Locate dark peak (Lx)
  ## ------------------------------------------------------
  
  lo_end <- round(N * 55 / 256)
  
  x_hi <- lo_end
  diff <- 0
  
  while (diff < round(N * 10 / 256)) {
    
    rng <- seq_len(x_hi)
    
    Lx <- rng[which.max(counts[rng])]
    
    diff <- x_hi - Lx
    
    x_hi <- x_hi + round(N * 25 / 256)
    
    if (x_hi >= N) {
      break
    }
  }
  
  ## ------------------------------------------------------
  ## Locate bright peak (Hx)
  ## ------------------------------------------------------
  
  x_lo <- round(N * 150 / 256)
  diff <- 0
  
  while (diff < round(N * 10 / 256)) {
    
    rng <- seq(x_lo, N)
    
    Hx <- rng[which.max(counts[rng])]
    
    diff <- Hx - x_lo
    
    x_lo <- x_lo - round(N * 25 / 256)
    
    if (x_lo < 1) {
      break
    }
  }
  
  ## fallback
  
  if (Lx >= Hx) {
    
    Lx <- which.max(counts[1:floor(N / 3)])
    
    Hx <- which.max(counts[ceiling(2 * N / 3):N]) +
      ceiling(2 * N / 3) - 1
  }
  
  ## ------------------------------------------------------
  ## Upper corner
  ## ------------------------------------------------------
  
  Hi <- min(counts[Hx], length(vals) / bins)
  
  slope <- Hi / Hx
  
  alpha <- atan(1 / slope)
  
  O <- rep(-Inf, N)
  
  for (i in Lx:Hx) {
    
    H <- slope * i - counts[i]
    
    O[i] <- H * sin(alpha)
  }
  
  Upp <- which.max(O)
  
  ## ------------------------------------------------------
  ## Lower corner
  ## ------------------------------------------------------
  
  Lo <- min(counts[Lx], length(vals) / bins)
  
  slope <- Lo / (N - Lx)
  
  alpha <- atan(1 / slope)
  
  O <- rep(-Inf, N)
  
  for (i in Lx:Hx) {
    
    H <- slope * (N - i) - counts[i]
    
    O[i] <- H * sin(alpha)
  }
  
  Low <- which.max(O)
  
  ## ------------------------------------------------------
  ## Convert bin positions to image values
  ## ------------------------------------------------------
  
  Low_val <- round(breaks[Low])
  
  Upp_val <- round(breaks[Upp])
  
  ## ------------------------------------------------------
  ## Thresholds
  ## ------------------------------------------------------
  
  T_lo <- round(Low_val + (Upp_val - Low_val) / 4)
  
  T_mid <- round(Low_val + (Upp_val - Low_val) / 2)
  
  T_hi <- round(Low_val + (Upp_val - Low_val) * 3 / 4)
  
  ## ------------------------------------------------------
  ## Classify regions
  ## ------------------------------------------------------
  
  
  veg_thr <- if (T_lo >= vmax/2) Low_val else T_lo
  sky_thr <- if (T_mid >= vmax/2) T_mid else T_hi
  veg_core <- img < veg_thr
  sky_core <- img > sky_thr
  mixed    <- !veg_core & !sky_core
  
  
  mix_thr <- round((veg_thr + sky_thr)/2)
  
  bw <- sky_core
  bw[mixed] <- img[mixed] >= mix_thr
  bw <- terra::as.int(bw)
  
  names(bw) <- names(img)
  
  
  
  list(
    image = bw,
    thresholds = c(veg_thr, mix_thr, sky_thr),
    midpoint = T_mid,
    corners = round(c(Low_val, Upp_val)),
    bins = c(Low = Low, Upp = Upp),
    peaks = c(Lx = Lx, Hx = Hx)
  )
}





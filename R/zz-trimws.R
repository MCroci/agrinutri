# Package-internal trimws(): same result as base::trimws(x) with the default
# which = "both" (the only form used in this package), but with the default
# regex engine. base::trimws() uses perl = TRUE, which on Windows costs about
# 0.2 ms per call; the lookups call it a dozen times per balance, and
# spatial_N_balance() runs one balance per pixel.
trimws <- function(x) sub("[ \t\r\n]+$", "", sub("^[ \t\r\n]+", "", x))

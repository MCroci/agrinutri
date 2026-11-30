#' Add an on-farm rate trial to a strip prescription
#'
#' Turns some machine passes of a prescription built with
#' [build_strip_prescription()] into full-length trial strips, each applied at a
#' fixed rate, so that the recommended dose can be tested in the field with the
#' same variable-rate spreader and the same machine file. The trial is a
#' randomised complete block design: the passes long enough to be used are split
#' into `n_rep` blocks across the field, and in each block a run of adjacent
#' passes receives the treatments in random order.
#'
#' The cells outside the trial keep the pattern of the prescription. With
#' `preserve_mean = TRUE` their doses are rescaled (within `min_dose` and
#' `max_dose`) so that the area-weighted mean of the whole field, trial
#' included, stays at `n_target`: the experiment does not change the nitrogen
#' total of the plan.
#'
#' @param rx An `sf` prescription from [build_strip_prescription()], with the
#'   columns `pass`, `dose` and `area_ha`.
#' @param rates Numeric vector of trial rates (kg ha\eqn{^{-1}}), one per
#'   treatment, optionally named (e.g. `c(low = 120, balance = 175, high = 230)`).
#'   At least two.
#' @param n_rep Number of blocks (replicates). Default 3.
#' @param n_target Field mean to keep (kg ha\eqn{^{-1}}). `NULL` (default) uses
#'   the area-weighted mean of `rx`.
#' @param min_dose,max_dose Bounds of the cells outside the trial when the mean
#'   is preserved. Default 80 and 120 percent of `n_target`.
#' @param preserve_mean Logical. Rescale the cells outside the trial so that the
#'   field mean equals `n_target`. Default `TRUE`.
#' @param min_length Passes shorter than this fraction of the longest pass (by
#'   area) are not used for the trial. Default 0.6.
#' @param edge_passes Number of passes skipped on each side of the field
#'   (headlands). Default 1.
#' @param seed Optional integer for a reproducible randomisation.
#'
#' @return `rx` with the trial doses and two new columns: `trial` (treatment
#'   name, `NA` outside the trial) and `block` (replicate, `NA` outside the
#'   trial). The attribute `"trial"` holds one row per trial strip (block, pass,
#'   treatment, rate, area).
#' @references Jin H, Shuvo Bakar K, Henderson BL, Bramley RGV, Gobbett DL (2021). An
#'   efficient geostatistical analysis tool for on-farm experiments targeted at localised
#'   treatment. Biosystems Engineering 205, 121-136. \doi{10.1016/j.biosystemseng.2021.02.009}
#' @seealso [build_strip_prescription()], [export_prescription()]
#' @export
#' @examplesIf requireNamespace("sf", quietly = TRUE)
#' farm  <- sf::st_read(system.file("extdata/piacenza_farm.geojson",
#'                                  package = "agrinutri"), quiet = TRUE)
#' rx <- build_strip_prescription(farm[farm$plot == "P01", ], machine_width = 24,
#'                                cell_length = 30, variability = "uniform",
#'                                n_target = 175)
#' ofe <- design_strip_trial(rx, rates = c(low = 125, balance = 175, high = 225),
#'                           n_rep = 3, seed = 1)
#' attr(ofe, "trial")
#' weighted.mean(ofe$dose, ofe$area_ha)     # still 175
design_strip_trial <- function(rx, rates, n_rep = 3, n_target = NULL,
                               min_dose = NULL, max_dose = NULL,
                               preserve_mean = TRUE, min_length = 0.6,
                               edge_passes = 1, seed = NULL) {
  if (!inherits(rx, "sf") || !all(c("pass", "dose", "area_ha") %in% names(rx)))
    stop("`rx` must be a prescription from build_strip_prescription() ",
         "(columns `pass`, `dose`, `area_ha`).", call. = FALSE)
  if (!is.numeric(rates) || length(rates) < 2 || any(!is.finite(rates)) || any(rates < 0))
    stop("`rates` must be at least two non-negative rates (kg/ha).", call. = FALSE)
  stopifnot(n_rep >= 1, min_length > 0, min_length <= 1, edge_passes >= 0)
  if (is.null(names(rates)) || any(!nzchar(names(rates))))
    names(rates) <- paste0("T", seq_along(rates))
  k <- length(rates)
  w <- rx$area_ha
  if (is.null(n_target)) n_target <- stats::weighted.mean(rx$dose, w)
  if (is.null(min_dose)) min_dose <- 0.8 * n_target
  if (is.null(max_dose)) max_dose <- 1.2 * n_target

  # passes that can carry a strip: long enough and away from the field sides
  pa <- tapply(w, rx$pass, sum)
  p_all <- sort(as.integer(names(pa)))
  inner <- p_all[p_all > min(p_all) + edge_passes - 1L & p_all < max(p_all) - edge_passes + 1L]
  ok <- inner[pa[as.character(inner)] >= min_length * max(pa)]
  if (length(ok) < n_rep * k)
    stop(sprintf("The field has %d usable passes; %d treatments x %d blocks need %d. ",
                 length(ok), k, n_rep, n_rep * k),
         "Use fewer rates or blocks, or a narrower machine width.", call. = FALSE)

  if (!is.null(seed)) {
    old <- if (exists(".Random.seed", envir = globalenv())) get(".Random.seed", envir = globalenv()) else NULL
    on.exit(if (is.null(old)) rm(".Random.seed", envir = globalenv()) else
              assign(".Random.seed", old, envir = globalenv()), add = TRUE)
    set.seed(seed)
  }
  # blocks: contiguous groups of usable passes; in each, a run of k adjacent
  # passes (adjacent in the list of usable passes) in random order
  grp <- split(ok, cut(seq_along(ok), n_rep, labels = FALSE))
  plan <- do.call(rbind, lapply(seq_along(grp), function(b) {
    g <- grp[[b]]
    start <- if (length(g) == k) 1L else sample.int(length(g) - k + 1L, 1L)
    data.frame(block = b, pass = g[start + seq_len(k) - 1L],
               trial = sample(names(rates)), stringsAsFactors = FALSE)
  }))
  plan$rate <- unname(rates[plan$trial])
  plan$area_ha <- as.numeric(pa[as.character(plan$pass)])

  m <- match(rx$pass, plan$pass)
  in_trial <- !is.na(m)
  rx$trial <- plan$trial[m]
  rx$block <- plan$block[m]
  rx$dose[in_trial] <- plan$rate[m[in_trial]]

  if (isTRUE(preserve_mean) && any(!in_trial)) {
    free_target <- (n_target * sum(w) - sum(rx$dose[in_trial] * w[in_trial])) / sum(w[!in_trial])
    rx$dose[!in_trial] <- .preserve_mean(rx$dose[!in_trial], w[!in_trial], free_target,
                                         lo = min_dose, hi = max_dose)
  }
  rx$dose <- round(rx$dose, 1)
  attr(rx, "trial") <- plan[order(plan$block, plan$pass), ]
  rx
}

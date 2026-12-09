#' CDC outbreak surveillance snapshot
#' @description A course-provided snapshot of CDC National Outbreak Reporting
#'   System records, including foodborne, waterborne and other transmission modes.
#' @format A list of 66,713 records. Fields vary by record and include year,
#'   month, state, primary_mode, setting, illnesses and etiology. Numeric
#'   quantities are stored as character strings; absent fields require explicit
#'   handling. The snapshot covers years 1971-2023.
#' @source <https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json>
#' @note Inherited from the course template, commit 8c4dc6a (November 10, 2026).
#'   The original download date is not recorded. The source RDA file has MD5
#'   `7e8efb51490a532ebe9982fe48d0f970`. For foodborne records, setting refers
#'   to food preparation. Reporting is voluntary; records may be revised by CDC.
#'   See <https://www.cdc.gov/nors/data/> and the foodborne analysis vignette.
#' @examples
#' data("waterborne", package="finalproject")
#' unique(unlist(lapply(waterborne, names)))
#' waterborne[[1]]
"waterborne"

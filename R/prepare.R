#' Prepare NHANES variables for the BMI and blood pressure analysis
#'
#' Retains all rows so a survey design can be constructed before subsetting
#' adults or complete cases. The input must contain the two 2009-2012 cycles.
#' @param x A data frame with the variables in `NHANES::NHANESraw`.
#' @return The input data with four-year examination weights, BMI per five
#'   units, and flags for adults, valid design information, and complete cases.
#' @export
#' @examples
#' if (requireNamespace("NHANES", quietly = TRUE)) {
#'   e <- new.env()
#'   utils::data("NHANESraw", package = "NHANES", envir = e)
#'   x <- prepare_nhanes(e$NHANESraw)
#'   sum(x$adult & x$valid_design & x$complete_primary)
#' }
prepare_nhanes <- function(x) {
  vars <- c("ID", "SurveyYr", "Age", "Sex", "Race1", "Education", "Poverty",
            "BMI", "BPSysAve", "WTMEC2YR", "SDMVPSU", "SDMVSTRA")
  if (!is.data.frame(x) || !all(vars %in% names(x)))
    stop("Input must contain the required NHANESraw variables.")
  if (anyNA(x$ID) || anyDuplicated(x$ID)) stop("Participant IDs must be unique and nonmissing.")
  if (!setequal(as.character(unique(x$SurveyYr)), c("2009_10", "2011_12")))
    stop("Expected the 2009_10 and 2011_12 survey cycles.")
  numeric_vars <- c("Age", "Poverty", "BMI", "BPSysAve", "WTMEC2YR", "SDMVPSU", "SDMVSTRA")
  if (!all(vapply(x[numeric_vars], is.numeric, logical(1)))) stop("Measurement and design variables must be numeric.")
  if (any(vapply(x[numeric_vars], function(v) any(!is.finite(v) & !is.na(v)), logical(1))))
    stop("Numeric variables cannot contain infinite values.")
  x$Sex <- factor(x$Sex)
  x$Race1 <- factor(x$Race1)
  x$Education <- factor(x$Education, ordered = FALSE)
  x$SurveyYr <- factor(x$SurveyYr)
  x$BMI5 <- x$BMI / 5
  x$weight4yr <- x$WTMEC2YR / 2
  x$adult <- !is.na(x$Age) & x$Age >= 40
  x$valid_design <- stats::complete.cases(x[c("weight4yr", "SDMVPSU", "SDMVSTRA")]) &
    !is.na(x$weight4yr) & x$weight4yr > 0
  base <- c("BMI5", "BPSysAve", "Age", "Sex", "Race1", "Education", "SurveyYr")
  x$complete_no_income <- stats::complete.cases(x[base])
  x$complete_primary <- x$complete_no_income & !is.na(x$Poverty)
  x
}

#' Classify food-preparation settings
#'
#' A semicolon-delimited record is retained only if every setting belongs to
#' the same comparison group. Missing, unknown, other, and mixed settings
#' return NA. Restaurant labels must start with `Restaurant:`.
#' @param x Character vector of CDC setting labels.
#' @return Character vector containing `Private home`, `Restaurant`, or NA.
#' @export
#' @examples
#' classify_setting(c("Private home/residence", "Restaurant: Buffet", "Unknown"))
classify_setting <- function(x) {
  vapply(as.character(x), function(s) {
    if (is.na(s) || !nzchar(trimws(s))) return(NA_character_)
    tokens <- trimws(strsplit(s, ";", fixed = TRUE)[[1]])
    home <- c("Private home/residence", "Residence - Single-family home", "Residence - Multi-unit housing")
    if (all(tokens %in% home)) return("Private home")
    if (all(grepl("^Restaurant:", tokens))) return("Restaurant")
    NA_character_
  }, character(1), USE.NAMES = FALSE)
}

#' Classify reported outbreak etiologies into broad groups
#'
#' Uses named bacterial, viral, and parasitic genera and an explicit toxin
#' list. Unknown/Other labels without a class return NA. Multiple agents in
#' one class retain that class; records spanning classes are `Mixed classes`.
#' A reported class such as `Unknown - Bacterium` is classified as bacteria,
#' but an unspecified token makes the entire record unclassified.
#' @param x Character vector of semicolon-delimited etiology labels.
#' @return Character vector of broad etiology classes, or NA.
#' @export
#' @examples
#' classify_etiology(c("Norovirus unknown", "Salmonella enterica", "Unknown"))
classify_etiology <- function(x) {
  classify_one <- function(s) {
    if (grepl("^(Bacillus|Brucella|Campylobacter|Clostridium|Enterobacter|Enterococcus|Escherichia|Listeria|Plesiomonas|Proteus|Salmonella|Shigella|Staphylococcus|Vibrio|Yersinia)( |$)", s) ||
        s %in% c("Other - Bacterium", "Unknown - Bacterium")) return("Bacterial")
    if (grepl("^(Astrovirus|Hepatitis A|Norovirus|Rotavirus|Sapovirus)( |$)", s) || s == "Other - Virus") return("Viral")
    if (grepl("^(Cryptosporidium|Cyclospora|Entamoeba|Giardia|Toxoplasma|Trichinella)( |$)", s) || s == "Other - Parasite") return("Parasitic")
    if (s %in% c("Amnesic shellfish poison", "Ciguatoxin", "Cleaning agents", "Histamine",
                 "Mycotoxins", "Neurotoxic shellfish poison", "Paralytic shellfish poison",
                 "Pesticides", "Plant/Herbal toxins", "Puffer fish tetrodotoxin",
                 "Scombroid toxin", "Other - Chemical/Toxin", "Unknown - Chemical/Toxin")) return("Chemical/toxin")
    NA_character_
  }
  vapply(as.character(x), function(s) {
    if (is.na(s) || !nzchar(trimws(s))) return(NA_character_)
    groups <- vapply(trimws(strsplit(s, ";", fixed = TRUE)[[1]]), classify_one, character(1))
    if (anyNA(groups)) return(NA_character_)
    if (length(unique(groups)) == 1L) groups[1] else "Mixed classes"
  }, character(1), USE.NAMES = FALSE)
}

#' Prepare the bundled CDC outbreak records
#'
#' Converts the list of records to a data frame and adds sequential eligibility
#' flags for foodborne outbreaks in 2009-2023, single-state/DC geography,
#' restaurant/home settings, and valid illness counts and months.
#' @param records A list of CDC records, such as `waterborne`.
#' @return A data frame retaining all input records and inclusion flags.
#' @export
#' @examples
#' data("waterborne", package = "finalproject")
#' x <- prepare_outbreaks(waterborne)
#' table(x$setting_group[x$eligible])
prepare_outbreaks <- function(records) {
  if (!is.list(records) || is.data.frame(records)) stop("Expected a list of outbreak records.")
  fields <- c(":id", "year", "month", "state", "primary_mode", "setting", "illnesses", "etiology", "etiology_status")
  values <- lapply(fields, function(k) vapply(records, function(z) {
    v <- z[[k]]
    if (is.null(v) || length(v) == 0L) NA_character_ else paste(as.character(v), collapse = ";")
  }, character(1)))
  x <- as.data.frame(stats::setNames(values, fields), check.names = FALSE, stringsAsFactors = FALSE)
  names(x)[1] <- "id"
  if (anyNA(x$id) || anyDuplicated(x$id)) stop("Outbreak IDs must be unique and nonmissing.")
  for (k in c("year", "month", "illnesses")) {
    value <- trimws(x[[k]])
    value[value == ""] <- NA_character_
    number <- suppressWarnings(as.numeric(value))
    if (any(!is.na(value) & (is.na(number) | !is.finite(number)))) stop(paste("Invalid numeric field:", k))
    x[[k]] <- number
  }
  x$food_period <- !is.na(x$primary_mode) & x$primary_mode == "Food" &
    !is.na(x$year) & x$year >= 2009 & x$year <= 2023 & x$year == floor(x$year)
  x$single_state <- x$state %in% c(datasets::state.name, "District of Columbia")
  x$setting_group <- factor(classify_setting(x$setting), levels = c("Private home", "Restaurant"))
  x$etiology_group <- factor(classify_etiology(x$etiology))
  x$valid_outcome <- !is.na(x$illnesses) & x$illnesses >= 2 & x$illnesses == floor(x$illnesses)
  x$valid_month <- !is.na(x$month) & x$month %in% 1:12
  season <- c("Winter", "Winter", "Spring", "Spring", "Spring", "Summer", "Summer", "Summer", "Fall", "Fall", "Fall", "Winter")
  x$season <- factor(ifelse(x$valid_month, season[match(x$month, 1:12)], NA_character_),
                     levels = c("Winter", "Spring", "Summer", "Fall"))
  x$eligible <- x$food_period & x$single_state & !is.na(x$setting_group) & x$valid_outcome & x$valid_month
  x
}

#' Summarize missing values
#' @param x A data frame.
#' @param variables Character vector of columns to summarize.
#' @return Data frame with variable, observed count, missing count and percent.
#' @export
#' @examples
#' missing_summary(data.frame(x = c(1, NA)), "x")
missing_summary <- function(x, variables = names(x)) {
  n <- nrow(x)
  missing <- vapply(x[variables], function(v) sum(is.na(v)), integer(1))
  data.frame(variable = variables, observed = n - missing, missing = missing,
             percent_missing = if (n) round(100 * missing / n, 1) else NA_real_, row.names = NULL)
}

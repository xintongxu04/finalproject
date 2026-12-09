test_that("setting classification does not include mixed or unknown records", {
  s <- c("Restaurant: Buffet;Restaurant: Sit-down dining",
         "Restaurant: Buffet;Private home/residence",
         "Private home/residence;Unknown", NA, "",
         "Residence - Single-family home;Residence - Multi-unit housing")
  expect_identical(classify_setting(s), c("Restaurant", NA, NA, NA, NA, "Private home"))
})

test_that("etiology handles unnamed agents and multiple classes explicitly", {
  s <- c("Norovirus unknown", "Unknown", "Unknown - Bacterium",
         "Salmonella enterica;Norovirus", "Norovirus;Unknown",
         "Norovirus Genogroup I;Norovirus Genogroup II", "Scombroid toxin")
  expect_identical(classify_etiology(s),
                   c("Viral", NA, "Bacterial", "Mixed classes", NA, "Viral", "Chemical/toxin"))
})

test_that("outbreak preparation excludes bad eligibility and catches malformed counts", {
  record <- list(":id" = "one", year = "2010", month = "12", state = "California",
                 primary_mode = "Food", setting = "Private home/residence", illnesses = "3")
  r2 <- record; r2[[":id"]] <- "two"; r2$state <- "Multistate"
  r3 <- record; r3[[":id"]] <- "three"; r3$month <- "13"
  r4 <- record; r4[[":id"]] <- "four"; r4$illnesses <- "1"
  x <- prepare_outbreaks(list(record, r2, r3, r4))
  expect_identical(x$eligible, c(TRUE, FALSE, FALSE, FALSE))
  expect_equal(as.character(x$season[1]), "Winter")
  expect_true(all(is.na(x$etiology_group)))
  expect_error(prepare_outbreaks(list(record, record)), "unique")
  record$illnesses <- "not a number"
  expect_error(prepare_outbreaks(list(record)), "Invalid numeric")
})

test_that("NHANES preparation keeps design rows and isolates missing income", {
  x <- data.frame(ID = 1:4, SurveyYr = c("2009_10", "2009_10", "2011_12", "2011_12"),
                  Age = c(20, 45, 60, 55), Sex = "female", Race1 = "White", Education = "College Grad",
                  Poverty = c(2, NA, 3, 4), BMI = 25, BPSysAve = 120,
                  WTMEC2YR = c(10, 20, 0, 40), SDMVPSU = c(1, 2, 1, 2), SDMVSTRA = c(75, 75, 90, 90))
  z <- prepare_nhanes(x)
  expect_equal(nrow(z), 4)
  expect_equal(z$weight4yr, c(5, 10, 0, 20))
  expect_identical(z$adult & z$valid_design & z$complete_primary, c(FALSE, FALSE, FALSE, TRUE))
  expect_true(z$complete_no_income[2])
  x$ID[2] <- 1
  expect_error(prepare_nhanes(x), "unique")
})

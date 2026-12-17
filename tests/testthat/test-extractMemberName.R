ma_senators <- subset(legislators::members, congress %in% c(115, 116) &
                        chamber == "Senate" & state_abbrev == "MA")

test_that("chamber, state and typo processing only affect matching", {
  input <- c("  WARRREN  ", "No such person", NA_character_)
  result <- extractMemberName(input, members = ma_senators, congress = 116,
                              chamber = "Senate",
                              state = "MA", typos = matrix(c("warrren", "warren"), ncol = 2),
                              verbose = FALSE)

  expect_identical(result$speaker, input)
  expect_equal(tolower(result$last_name), c("warren", NA, NA))
})

test_that("each match retains the source text and other input columns", {
  input <- data.frame(text = c("Elizabeth Warren and Edward Markey", "No such person", "WARREN"),
                      session = c(116, 115, 116), speaker = letters[1:3],
                      stringsAsFactors = FALSE)
  result <- extractMemberName(input, col_name = "text", members = ma_senators,
                              congress = "session", chamber = "Senate", state = "MA",
                              typos = NULL, verbose = FALSE)

  expect_equal(result$data_id, c(1, 1, 3, 2))
  expect_identical(result$text, input$text[result$data_id])
  expect_identical(result$speaker, input$speaker[result$data_id])
})

test_that("reserved output columns retain their metadata", {
  metadata <- list(chamber = "Senate", state_abbrev = "MA", congress = 116)
  for (key in names(metadata)) {
    result <- extractMemberName("Elizabeth Warren", col_name = key,
                                members = ma_senators, congress = 116,
                                chamber = "Senate", state = "MA",
                                typos = NULL, verbose = FALSE)
    expect_equal(result[[key]], metadata[[key]])
  }
})

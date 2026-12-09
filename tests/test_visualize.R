library(testthat)
source("analysis/R/visualize.R")
fasta <- "analysis/demo/assembly.fasta"
quality <- "analysis/demo/quality_report.tsv"
test_that("assembly metrics match synthetic fixture", {
  x <- read_lengths(fasta)
  expect_equal(x$bp, c(1000, 600, 400))
  expect_equal(x$cumulative, c(.5, .8, 1))
})
test_that("quality selection matches Python defaults and boundary", {
  x <- read_mags(quality)
  expect_equal(x$Name[x$selected], c("synthetic_A", "synthetic_B"))
  expect_equal(sum(read_mags(quality, 95, 6)$selected), 2)
})
test_that("invalid inputs are rejected", {
  p <- tempfile()
  writeLines(c(">empty", ">valid", "ACGT"), p)
  expect_error(read_lengths(p), "Empty contig")
  expect_error(read_mags(quality, 101, 5), "Invalid thresholds")
  writeLines(c("Name\tCompleteness\tContamination", "x\t101\t1"), p)
  expect_error(read_mags(p), "Invalid percentages")
  unlink(p)
})
test_that("report produces all outputs", {
  out <- tempfile()
  result <- make_report(fasta, quality, out, TRUE)
  expect_equal(result$metrics$n50_bp, 1000)
  expect_equal(result$summary$selected, 2)
  expect_true(all(file.exists(file.path(out, c("report.md", "session_info.txt", "assembly_metrics.tsv", "mag_summary.tsv", "mag_quality.tsv", "contig_lengths.png", "cumulative_assembly.png", "mag_quality.png", "mag_scores.png")))))
  expect_true(any(grepl("SYNTHETIC DEMONSTRATION", readLines(file.path(out, "report.md")))))
  unlink(out, recursive = TRUE)
})

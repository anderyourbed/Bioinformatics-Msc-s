# Descriptive metagenomics visualization; no inferential claims.
library(tidyverse)

read_lengths <- function(path) {
  lines <- trimws(readLines(path, warn = FALSE))
  lines <- lines[nzchar(lines)]
  if (!length(lines) || !startsWith(lines[1], ">")) stop("Invalid FASTA")
  headers <- startsWith(lines, ">")
  if (any(!grepl("^[ACGTRYSWKMBDHVN]+$", toupper(lines[!headers])))) stop("Invalid DNA")
  groups <- cumsum(headers)
  lengths <- tibble(group = groups, bp = ifelse(headers, 0L, nchar(lines))) |>
    group_by(group) |> summarise(bp = sum(bp), .groups = "drop")
  if (any(lengths$bp <= 0)) stop("Empty contig")
  lengths |> arrange(desc(bp)) |> mutate(rank = row_number(), cumulative = cumsum(bp) / sum(bp))
}

read_mags <- function(path, completeness = 90, contamination = 5) {
  if (any(!is.finite(c(completeness, contamination))) ||
      any(c(completeness, contamination) < 0 | c(completeness, contamination) > 100)) stop("Invalid thresholds")
  x <- read_tsv(path, col_types = cols(Name = col_character(), Completeness = col_double(), Contamination = col_double()), show_col_types = FALSE)
  if (!all(c("Name", "Completeness", "Contamination") %in% names(x)) || !nrow(x)) stop("Invalid MAG table")
  if (anyNA(x$Name) || any(!nzchar(x$Name)) || anyDuplicated(x$Name)) stop("Invalid MAG identifiers")
  for (v in list(x$Completeness, x$Contamination)) {
    if (any(!is.finite(v)) || any(v < 0 | v > 100)) stop("Invalid percentages")
  }
  x |> mutate(selected = Completeness >= completeness & Contamination < contamination,
              quality_score = Completeness - 5 * Contamination)
}

make_report <- function(fasta, quality, outdir, synthetic = FALSE, completeness = 90, contamination = 5) {
  lengths <- read_lengths(fasta)
  mags <- read_mags(quality, completeness, contamination)
  if (dir.exists(outdir) || file.exists(outdir)) stop("Output already exists")
  dir.create(outdir, recursive = TRUE)
  label <- if (synthetic) "SYNTHETIC DEMONSTRATION" else "User-supplied data; provenance not verified"
  l50 <- which(lengths$cumulative >= .5)[1]
  metrics <- tibble(contigs = nrow(lengths), total_bp = sum(lengths$bp),
                    n50_bp = lengths$bp[l50], l50 = l50,
                    mean_bp = mean(lengths$bp), median_bp = median(lengths$bp),
                    largest_bp = max(lengths$bp))
  summary <- mags |> summarise(total = n(), selected = sum(selected),
                              median_completeness = median(Completeness),
                              median_contamination = median(Contamination))
  write_tsv(metrics, file.path(outdir, "assembly_metrics.tsv"))
  write_tsv(summary, file.path(outdir, "mag_summary.tsv"))
  write_tsv(mags, file.path(outdir, "mag_quality.tsv"))
  plots <- list(
    contig_lengths = ggplot(lengths, aes(rank, bp)) + geom_col(fill = "#356b9a") +
      labs(x = "Contig rank", y = "Length (bp)", title = "Contig lengths"),
    cumulative_assembly = ggplot(lengths, aes(rank, cumulative)) + geom_line() + geom_point() +
      geom_hline(yintercept = .5, linetype = 2) + scale_y_continuous(labels = scales::label_percent()) +
      labs(x = "Contig rank", y = "Cumulative assembly fraction", title = "Assembly continuity"),
    mag_quality = ggplot(mags, aes(Completeness, Contamination, colour = selected)) +
      geom_point(size = 3) + geom_vline(xintercept = completeness, linetype = 2) +
      geom_hline(yintercept = contamination, linetype = 2) +
      scale_colour_manual(values = c("TRUE" = "#087f5b", "FALSE" = "#777777")) +
      labs(title = "MAG quality screening", x = "Completeness (%)", y = "Contamination (%)", colour = "Selected"),
    mag_scores = ggplot(mags, aes(reorder(Name, quality_score), quality_score, fill = selected)) +
      geom_col() + coord_flip() + scale_fill_manual(values = c("TRUE" = "#087f5b", "FALSE" = "#777777")) +
      labs(x = "MAG", y = "Completeness - 5 x contamination", title = "Descriptive MAG ranking", fill = "Selected")
  )
  for (name in names(plots)) {
    ggsave(file.path(outdir, paste0(name, ".png")), plots[[name]] + theme_minimal(base_size = 12) +
      labs(subtitle = label), width = 8, height = 5, dpi = 150)
  }
  writeLines(c("# Metagenomics visualization report", "", label, "",
    sprintf("N50: %s bp; L50: %s; total: %s bp.", metrics$n50_bp, l50, metrics$total_bp),
    sprintf("Selected: %s of %s; completeness >= %s%%; contamination < %s%%.", summary$selected, summary$total, completeness, contamination),
    "Numerical screening is not MIMAG certification. N50 does not measure accuracy.",
    "Descriptive statistics only; no biological replicates or inferential tests.", "",
    unlist(lapply(names(plots), function(n) c(paste0("![", n, "](", n, ".png)"), "")))),
    file.path(outdir, "report.md"))
  capture.output(sessionInfo(), file = file.path(outdir, "session_info.txt"))
  invisible(list(metrics = metrics, summary = summary))
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (!(length(args) %in% c(3, 4)) || (length(args) == 4 && args[4] != "--synthetic"))
    stop("Usage: Rscript analysis/R/visualize.R FASTA CHECKM2_TSV OUTDIR [--synthetic]")
  make_report(args[1], args[2], args[3], length(args) == 4)
}

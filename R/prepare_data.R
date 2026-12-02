# builds the sample used by the analysis notebook
# DO NOT RE-RUN
# Running again would get a different sample from OpenPowerlifting, which would change every number.
# The notebook will only read data/opl_sample_5000.csv
#
# PACKAGES: none
# OUT_DIR: folder the four output files are written to (default: the working directory)
# BULK_ZIP: path to an already-downloaded zip, to skip the ~172 MB download

OUT_DIR <- "."
BULK_ZIP <- NA
SEED <- 355
N_SAMPLE <- 5000

# Download bulk CSV
if (is.na(BULK_ZIP)) {
    BULK_ZIP <- file.path(tempdir(), "opl.zip")
    url <- "https://openpowerlifting.gitlab.io/opl-csv/files/openpowerlifting-latest.zip"
    download.file(url, BULK_ZIP, mode = "wb")
}

unzip_dir <- file.path(tempdir(), "opl_unzipped")
dir.create(unzip_dir, showWarnings = FALSE)
unzip(BULK_ZIP, exdir = unzip_dir)

bulk_csv <- list.files(unzip_dir, pattern = "\\.csv$", recursive = TRUE, full.names = TRUE)[1]
snapshot <- basename(dirname(bulk_csv))

# Only read certain cols
keep <- c("Name", "Sex", "Event", "Equipment", "Age", "AgeClass", "BodyweightKg", "Best3SquatKg", "Best3BenchKg", "Best3DeadliftKg", "TotalKg", "Dots", "Place", "Federation", "Date", "MeetCountry")

header <- names(read.csv(bulk_csv, nrows = 1, check.names = FALSE))
col_classes <- ifelse(header %in% keep, NA, "NULL")

raw <- read.csv(bulk_csv, colClasses = col_classes, check.names = FALSE)

# EVENT == "SBD" (full power) so TotalKg is just squat + bench + deadlift
# Filter to only M and F and 4 most populated classes lifters are in
# Failed or missing lifts are 0, negative or NA, so filter those out
# And only include ages 15-79 to trim sparse trails
d <- raw[raw$Event == "SBD" &
    raw$Sex %in% c("M", "F") &
    raw$Equipment %in% c("Raw", "Wraps", "Single-ply", "Multi-ply") &
    !is.na(raw$TotalKg) & raw$TotalKg > 0 &
    !is.na(raw$BodyweightKg) & raw$BodyweightKg > 0 &
    !is.na(raw$Age) & raw$Age >= 15 & raw$Age <= 79 &
    !is.na(raw$Best3SquatKg) & raw$Best3SquatKg > 0 &
    !is.na(raw$Best3BenchKg) & raw$Best3BenchKg > 0 &
    !is.na(raw$Best3DeadliftKg) & raw$Best3DeadliftKg > 0, ]

# One row per lifter
ord <- order(d$Name, d$Date, d$TotalKg, decreasing = TRUE)
d <- d[ord, ]
pop <- d[!duplicated(d$Name), ]

# Population summary
num_vars <- c(
    "TotalKg", "BodyweightKg", "Age", "Dots",
    "Best3SquatKg", "Best3BenchKg", "Best3DeadliftKg"
)
pop_summary <- data.frame(
    variable = num_vars,
    n = sapply(num_vars, function(v) sum(!is.na(pop[[v]]))),
    mean = sapply(num_vars, function(v) mean(pop[[v]], na.rm = TRUE)),
    sd = sapply(num_vars, function(v) sd(pop[[v]], na.rm = TRUE)),
    median = sapply(num_vars, function(v) median(pop[[v]], na.rm = TRUE)),
    row.names = NULL
)
pop_counts <- rbind(
    data.frame(
        variable = "Equipment",
        level = names(table(pop$Equipment)),
        n = as.integer(table(pop$Equipment))
    ),
    data.frame(
        variable = "Sex",
        level = names(table(pop$Sex)),
        n = as.integer(table(pop$Sex))
    )
)

# Seeded random sample
# Sample of lifters from data is fixed
set.seed(SEED)
samp <- pop[sample(nrow(pop), N_SAMPLE), ]
samp <- samp[, setdiff(names(samp), "Name")]
message("Sample drawn: ", nrow(samp), " lifters (seed ", SEED, ")")

# Write outputs
write.csv(samp, file.path(OUT_DIR, "opl_sample_5000.csv"), row.names = FALSE)
write.csv(pop_summary, file.path(OUT_DIR, "population_summary.csv"), row.names = FALSE)
write.csv(pop_counts, file.path(OUT_DIR, "population_counts.csv"), row.names = FALSE)
writeLines(
    c(
        paste("snapshot:", snapshot),
        paste("population_n:", nrow(pop)),
        paste("sample_n:", nrow(samp)),
        paste("seed:", SEED),
        paste("prepared:", format(Sys.Date()))
    ),
    file.path(OUT_DIR, "provenance.txt")
)

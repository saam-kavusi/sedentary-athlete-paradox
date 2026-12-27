# NHANES 2017–2018 public-use files
dir.create("data", showWarnings = FALSE)
options(timeout = max(300, getOption("timeout")))
base_url <- "https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/"
for (name in c("PAQ_J.xpt", "BMX_J.xpt", "DEMO_J.xpt")) {
  dest <- file.path("data", name)
  if (!file.exists(dest)) {
    tmp <- tempfile(tmpdir = "data", fileext = ".xpt")
    download.file(paste0(base_url, name), tmp, mode = "wb")
    stopifnot("SEQN" %in% names(haven::read_xpt(tmp)))
    stopifnot(file.rename(tmp, dest))
  }
  message("Ready: ", dest)
}

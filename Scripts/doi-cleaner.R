doi_cleaner <- function(dois) {
  clean_doi <- dois
  if (!sjmisc::is_empty(dois) && nrow(clean_doi) > 0L) {
    vals <- as.character(clean_doi$DOI)
    # Remove colchetes e prefixo opcional [doi:...]
    vals <- gsub("\\[|\\]", "", vals)
    vals <- trimws(vals)
    # Remove prefixos de DOI e URLs oficiais (http/https, www., dx.)
    vals <- sub("^doi:\\s*", "", vals, ignore.case = TRUE)
    vals <- sub("^doi\\s+", "", vals, ignore.case = TRUE)
    vals <- sub("^https?://(www\\.)?(dx\\.)?doi\\.org/", "", vals, ignore.case = TRUE)
    # Descarta URLs que não sejam DOI
    is_url <- !is.na(vals) & grepl("^(https?://|www\\.)", vals, ignore.case = TRUE)
    vals[is_url] <- NA_character_
    vals <- trimws(vals)
    vals[vals == ""] <- NA_character_
    clean_doi$DOI <- vals
  }
  clean_doi
}

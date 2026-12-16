# all packages required for this R project
# Create using PACKUP add-in to generate this code with all the required libraries for this Rmd
# 1. create code chunk
# 2. library(packup)
# 3. packup()

# set default directory
options(repos = list(CRAN = "https://cran.rstudio.com/"))

# set timeout to download packages, in seconds
options(timeout = 360)

# most packages work fine if installed from CRAN
packs.cran <-
  c(
    "alluvial",
    "anytime",
    "BBmisc",
    "beepr",
    "bsplus",
    "cowplot",
    "chromote",
    "corpora",
    "curl",
    "data.tree",
    "details",
    "devtools",
    "evaluate",
    "extrafont",
    # plyr first, then dplyr
    "plyr",
    "dplyr",
    "DT",
    "fontawesome",
    "geobr",
    "glue",
    "ggalluvial",
    "ggplot2",
    "ggpubr",
    "ggraph",
    "ggtext",
    "ggwordcloud",
    "googleLanguageR",
    "grid",
    "gridExtra",
    "gtsummary",
    "hrbrthemes",
    "htmlwidgets",
    "httpuv",
    "xml2",
    "htmltools",
    "httr",
    "igraph",
    "janitor",
    "kableExtra",
    "knitr",
    "lemon",
    "lubridate",
    "magrittr",
    "maps",
    "networkD3",
    "openxlsx",
    "pacman",
    "parallelly",
    "pdftools",
    "png",
    "raster",
    "Rcpp",
    "RColorBrewer",
    "readtext",
    "readr",
    "readxl",
    "remote",
    "remotes",
    "rmarkdown",
    "Rmisc",
    "roadoi",
    "rorcid",
    "sessioninfo",
    "sf",
    "sjmisc",
    "spatstat.linnet",
    "stringr",
    "svDialogs",
    "tau",
    "terra",
    "text2sdg",
    "tidyverse",
    "tinytable",
    "tinytex",
    "tm",
    "tools",
    "units",
    "usethis",
    "vioplot",
    "webshot",
    "webshot2",
    "yaml"
  )

# other packages work better if installed from github
packs.git <-
  c(
    "cssparser",
    "geobr",
    "packup",
    "rcrossref",
    "rscopus",
    "sf",
    "pacman"
    #    "textreadr"
  )

# Check dependencies without changing the local R or TeX installation during
# document rendering. Install/update dependencies as a separate setup step.
packs <- unique(c(packs.cran, packs.git))
missing.packs <- packs[!vapply(
  packs,
  requireNamespace,
  logical(1),
  quietly = TRUE
)]

if (length(missing.packs) > 0) {
  stop(
    "Pacotes R ausentes: ",
    paste(missing.packs, collapse = ", "),
    ". Instale as dependências antes de renderizar os documentos."
  )
}

for (i in seq_along(packs)) {
  library(packs[i], character.only = TRUE)
}

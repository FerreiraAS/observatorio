# O campo site de index.Rmd fornece a pasta raiz em input.
site <- rmarkdown::default_site_generator(input)
renderizar <- site$render
destino <- file.path(input, site$output_dir, "PPG", "Images")

site$render <- function(...) {
  resultado <- renderizar(...)

  # O build completo recria a pasta de saída. Copiar só depois dessa etapa.
  logos <- file.path(input, "PPG", "Images", c("logo-programa.png", "logo-cep.png"))
  logos <- logos[file.exists(logos)]
  if (length(logos)) {
    dir.create(destino, recursive = TRUE, showWarnings = FALSE)
    copiados <- file.copy(logos, destino, overwrite = TRUE)
    if (!all(copiados)) {
      stop("Falha ao copiar ", paste(basename(logos[!copiados]), collapse = ", "))
    }
  }
  invisible(resultado)
}

site

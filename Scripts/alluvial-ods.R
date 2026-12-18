alluvial_ods <- function(classificacao, produtos, cores) {
  ano <- produtos$Ano[match(classificacao$id_producao, produtos[["ID da Produção"]])]
  objetivos <- paste("ODS", 1:17)
  dados <- classificacao |>
    dplyr::mutate(Ano = ano) |>
    dplyr::filter(analisado, !is.na(Ano)) |>
    tidyr::separate_rows(ODS, sep = ", ") |>
    dplyr::filter(ODS %in% objetivos) |>
    dplyr::distinct(Ano, id_producao, ODS) |>
    dplyr::count(Ano, ODS)

  anos <- sort(unique(ano[which(classificacao$analisado)]))
  if (!nrow(dados) || length(anos) < 2) return(invisible(NULL))

  # O fluxo afunila até zero nos anos sem associações ao objetivo.
  dados <- dados |>
    tidyr::complete(Ano = anos, ODS, fill = list(n = 0L)) |>
    dplyr::mutate(ODS = factor(ODS, levels = objetivos))

  # A escala comum em raiz quadrada mantém os fluxos pequenos visíveis.
  dados$altura <- sqrt(dados$n)
  topo <- max(1, dados$altura)
  # Interpolar sem criar picos entre os anos e fechar as pontas de cada faixa.
  x <- seq_along(anos)
  grade <- seq(0.5, length(anos) + 0.5, by = 0.025)
  nos <- c(0.5, x, length(anos) + 0.5)
  i <- findInterval(grade, nos, rightmost.closed = TRUE)
  t <- (grade - nos[i]) / (nos[i + 1] - nos[i])
  peso <- (1 - cos(pi * t)) / 2
  interpolar <- function(altura) {
    h <- c(0, altura, 0)
    (1 - peso) * h[i] + peso * h[i + 1]
  }
  faixas <- dados |>
    dplyr::arrange(Ano) |>
    dplyr::group_by(ODS) |>
    dplyr::reframe(posicao = grade, raio = interpolar(altura))

  ggplot2::ggplot(dados) +
    ggplot2::geom_ribbon(data = faixas, stat = "identity",
                         ggplot2::aes(x = posicao, ymin = -raio, ymax = raio, fill = ODS)) +
    ggplot2::scale_x_continuous(breaks = x, labels = anos, expand = c(0, 0)) +
    ggplot2::facet_grid(rows = ggplot2::vars(ODS), switch = "y") +
    ggplot2::scale_fill_manual(values = setNames(cores, objetivos)) +
    ggplot2::scale_y_continuous(limits = c(-topo, topo), expand = c(0, 0)) +
    ggplot2::labs(title = "Evolução anual das associações por ODS",
                  x = NULL, y = NULL) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(hjust = 0.5),
      plot.background = ggplot2::element_rect(fill = "transparent", colour = NA),
      text = ggplot2::element_text(colour = "white"),
      axis.text.x = ggplot2::element_text(colour = "white"),
      axis.text.y = ggplot2::element_blank(),
      strip.text.y.left = ggplot2::element_text(angle = 0, colour = "white", face = "bold"),
      panel.grid = ggplot2::element_blank(),
      panel.background = ggplot2::element_rect(fill = "transparent", colour = NA),
      legend.position = "none"
    )
}

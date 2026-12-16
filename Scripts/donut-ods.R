cores_ods <- c("#E5243B", "#DDA63A", "#4C9F38", "#C5192D", "#FF3A21", "#26BDE2",
             "#FCC30B", "#A21942", "#FD6925", "#DD1367", "#FD9D24", "#BF8B2E",
             "#3F7E44", "#0A97D9", "#56C02B", "#00689D", "#19486A")

donut_ods <- function(classificacao, titulos, no_index = FALSE) {
  analisados <- classificacao[classificacao$analisado, ]
  pendentes <- sum(classificacao$ODS == "Tradução pendente", na.rm = TRUE)
  cat(sprintf("<p>Produções analisadas: <strong>%d de %d</strong>. Aguardando tradução: %d.</p>\n\n",
              nrow(analisados), nrow(classificacao), pendentes))
  if (!nrow(analisados)) return(invisible(NULL))
  rotulos <- strsplit(analisados$ODS, ", ", fixed = TRUE)
  n <- vapply(paste("ODS", 1:17), function(ods) {
    sum(vapply(rotulos, function(x) ods %in% x, logical(1)))
  }, integer(1))
  total <- sum(n)
  if (!total) return(cat("Nenhum ODS identificado nas produções analisadas.\n\n"))
  com_ods <- sum(startsWith(analisados$ODS, "ODS "))
  pct <- function(x) paste0(formatC(100 * x, digits = 1, format = "f", decimal.mark = ","), "%")
  ids <- which(n > 0)
  proporcao <- n / total
  inicio <- cumsum(proporcao) - proporcao
  if (no_index) {
    cat('<div class="ods-donut-index">')
  } else {
    cat('<div class="ods-resumo">')
  }
  pagina <- if (no_index) "ods.html" else ""
  cor_texto <- if (no_index) "white" else "#172735"
  cat('<svg viewBox="0 0 300 300" role="group" aria-label="Distribuição das associações por ODS">')
  for (i in ids) {
    descricao <- sprintf("%s — %d (%s)", titulos[i], n[i], pct(proporcao[i]))
    # Circunferência normalizada em 100 unidades. O espaço entre fatias é apenas visual.
    arco <- 100 * proporcao[i]
    gap <- if (length(ids) == 1) 0 else min(0.25, arco / 5)
    cat(sprintf('<a href="%s#ods-%d" aria-label="%s"><title>%s</title><circle cx="150" cy="150" r="119" fill="none" stroke="%s" stroke-width="48" pathLength="100" stroke-dasharray="%.6f 100" transform="rotate(%.6f 150 150)"/></a>',
                pagina, i, descricao, descricao, cores_ods[i], arco - gap, 360 * inicio[i] - 90))
  }
  cat(sprintf('<g text-anchor="middle" fill="%s"><text x="150" y="148" font-size="48" font-weight="700">%d</text><text x="150" y="174" font-size="16">associações</text></g></svg>', cor_texto, total))
  cat('<div class="ods-legenda"><div><strong>Objetivo</strong><strong>N</strong><strong>%</strong></div>')
  for (i in ids) {
    cat(sprintf('<a href="%s#ods-%d"><span><i style="background:%s"></i>%s</span><b>%d</b><span>%s</span></a>',
                pagina, i, cores_ods[i], titulos[i], n[i], pct(proporcao[i])))
  }
  cat('</div></div>\n\n')
}

# Versão estática para HTML e PDF, com a numeração dos objetivos na própria rosca.
donut_relatorio_ods <- function(n, analisados) {
  total <- sum(n)
  ids <- which(n > 0)
  grid::grid.newpage()
  grid::grid.circle(r = 0.39, gp = grid::gpar(fill = "#E5E9ED", col = NA))
  if (total > 0) {
    limites <- pi / 2 - 2 * pi * c(0, cumsum(n[ids])) / total
    for (j in seq_along(ids)) {
      i <- ids[j]
      ang <- seq(limites[j], limites[j + 1], length.out = 250)
      grid::grid.polygon(x = c(0.5, 0.5 + 0.39 * cos(ang)),
                         y = c(0.5, 0.5 + 0.39 * sin(ang)),
                         gp = grid::gpar(fill = cores_ods[i], col = "white", lwd = 1.2))
      meio <- mean(ang)
      grid::grid.text(i, 0.5 + 0.45 * cos(meio), 0.5 + 0.45 * sin(meio),
                      gp = grid::gpar(fontsize = 12, fontface = "bold"))
    }
  }
  grid::grid.circle(r = 0.25, gp = grid::gpar(fill = "white", col = NA))
  grid::grid.text(if (analisados) total else "—", y = 0.53,
                  gp = grid::gpar(fontface = "bold", fontsize = 30))
  grid::grid.text(if (total == 1) "associação" else "associações", y = 0.44,
                  gp = grid::gpar(fontsize = 12))
}

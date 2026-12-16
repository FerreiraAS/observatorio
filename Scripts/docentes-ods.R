# O vínculo de cada autor é o da planilha do ano da produção.
contar_ods_docentes <- function(classificacao, arquivos) {
  ler <- function(arquivo, aba) {
    readxl::read_excel(arquivo, sheet = aba, col_types = "text")
  }
  vinculos <- lapply(arquivos, function(arquivo) {
    docentes <- ler(arquivo, "Docentes") |>
      dplyr::transmute(
        pessoa = `Identificador da Pessoa`,
        Docente = stringr::str_to_title(`Nome Docente`, locale = "pt"),
        nivel = factor(Categoria, levels = c("PERMANENTE", "COLABORADOR"),
                       labels = c("Permanente", "Colaborador"))
      ) |>
      dplyr::filter(!is.na(nivel), !is.na(pessoa))
    autores <- ler(arquivo, "Produções - Autores") |>
      dplyr::filter(`Categoria do Autor` == "Docente") |>
      dplyr::select(pessoa = `ID Pessoa do Autor`, id_producao = `ID da Produção`)
    dplyr::left_join(docentes, autores, by = "pessoa")
  }) |> dplyr::bind_rows()

  objetivos <- classificacao |>
    dplyr::select(id_producao, ODS) |>
    tidyr::separate_longer_delim(ODS, delim = ", ") |>
    dplyr::mutate(ODS = match(ODS, paste("ODS", 1:17))) |>
    dplyr::filter(!is.na(ODS))

  contagens <- vinculos |>
    dplyr::distinct(nivel, pessoa, id_producao) |>
    dplyr::inner_join(objetivos, by = "id_producao", relationship = "many-to-many") |>
    dplyr::count(nivel, pessoa, ODS)

  # Manter também docentes e objetivos sem produções classificadas.
  vinculos |>
    dplyr::distinct(nivel, pessoa, .keep_all = TRUE) |>
    dplyr::select(nivel, pessoa, Docente) |>
    tidyr::expand_grid(ODS = 1:17) |>
    dplyr::left_join(contagens, by = c("nivel", "pessoa", "ODS")) |>
    tidyr::replace_na(list(n = 0L)) |>
    tidyr::pivot_wider(names_from = ODS, names_prefix = "ods_", values_from = n) |>
    dplyr::arrange(nivel, Docente, .locale = "pt") |>
    dplyr::select(-pessoa)
}

tabela_ods_docentes <- function(dados) {
  dados |>
    gtsummary::as_gtsummary() |>
    gtsummary::modify_header(Docente = "**Docente**",
                             !!!stats::setNames(as.list(paste0("**", 1:17, "**")), paste0("ods_", 1:17))) |>
    gtsummary::modify_column_alignment(Docente, align = "left") |>
    gtsummary::as_gt(groupname_col = "nivel", id = "ods_docentes") |>
    gt::tab_spanner(label = "ODS", columns = dplyr::starts_with("ods_")) |>
    gt::cols_width(Docente ~ gt::px(235)) |>
    gt::tab_options(row_group.font.weight = "bold", data_row.padding = gt::px(5),
                    table.width = gt::pct(100))
}

grafico_ods_docentes <- function(dados, cores, titulos) {
  tags <- htmltools::tags
  # Escolher o texto de maior contraste sobre a cor de cada objetivo.
  rgb <- grDevices::col2rgb(cores) / 255
  linear <- ifelse(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055)^2.4)
  luminancia <- colSums(linear * c(0.2126, 0.7152, 0.0722))
  texto <- ifelse(luminancia > 0.179, "black", "white")

  linha <- function(i) {
    n <- unlist(dados[i, paste0("ods_", 1:17)], use.names = FALSE)
    ids <- which(n > 0)
    circulos <- lapply(ids, function(j) {
      descricao <- paste(titulos[j], "—", n[j], if (n[j] == 1) "produção" else "produções")
      tags$a(href = paste0("#ods-", j), title = descricao, `aria-label` = descricao,
             style = sprintf("background-color:%s;color:%s", cores[j], texto[j]), j)
    })
    tags$tr(
      tags$th(scope = "row", dados$Docente[i]),
      tags$td(if (length(ids)) tags$div(class = "ods-circulos", circulos)
              else tags$span(class = "ods-ausente", "Sem ODS identificado"))
    )
  }

  grupos <- split(seq_len(nrow(dados)), dados$nivel, drop = TRUE)
  tags$table(class = "ods-mapa", `aria-label` = "Objetivos associados por docente e categoria",
    tags$thead(tags$tr(tags$th(scope = "col", "Docente"), tags$th(scope = "col", "ODS associados"))),
    lapply(names(grupos), function(nivel) {
      tags$tbody(
        tags$tr(tags$th(scope = "rowgroup", colspan = 2, nivel)),
        lapply(grupos[[nivel]], linha)
      )
    })
  )
}

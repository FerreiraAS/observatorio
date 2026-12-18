if (knitr::is_html_output()){
  cat('\n\n')
}
cat('**Fontes**: [**Plataforma Sucupira**](https://sucupira.capes.gov.br)')
cat(', ')
cat('[**Altmetric**](https://www.altmetric.com)')
cat(', ')
cat('[**Dimensions**](https://www.dimensions.ai)')
cat(', ')
cat('[**SJR**](https://www.scimagojr.com)')
cat(', ')
cat('[**CiteScore**](https://www.scopus.com/sources)')
cat(', ')
cat('[**PlumX**](https://plu.mx)')
cat(', ')
cat('[**Qualis**](https://sucupira-legado.capes.gov.br/sucupira/public/consultas/coleta/veiculoPublicacaoQualis/listaConsultaGeralPeriodicos.xhtml)')
cat(', ')
cat('[**CrossRef**](https://www.crossref.org)')
cat(', ')
cat('[**DOAJ**](https://doaj.org)')
cat('\n\n')
if (knitr::is_html_output() && !identical(knitr::current_input(), "index.Rmd")) {
  cat('<br><a style="float:right" href="#top"><b>Início &nbsp;</b>', fontawesome::fa('circle-arrow-up'), '</a><br>')
}

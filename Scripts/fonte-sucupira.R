if (knitr::is_html_output()){
  cat('\n\n')
}
cat('**Fontes**: [**Plataforma Sucupira**](https://sucupira.capes.gov.br)')
cat('\n\n')
if (knitr::is_html_output() && !identical(knitr::current_input(), "index.Rmd")) {
  cat('<br><a style="float:right" href="#top"><b>Início &nbsp;</b>', fontawesome::fa('circle-arrow-up'), '</a><br>')
}

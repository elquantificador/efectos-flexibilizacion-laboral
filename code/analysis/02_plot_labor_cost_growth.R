# ============================================================
# Graficar el crecimiento de salarios y coste laboral
# Author: José Luis Solá
# Purpose: Agregar el panel por año, calcular el crecimiento de salarios,
#   seguridad social y coste laboral total y exportar los gráficos
#   dinámicos (dygraphs) en HTML y PNG. Código del autor; en la adaptación
#   a la plantilla solo cambiaron las rutas y se quitó la instalación de
#   PhantomJS, que ahora es un paso previo (ver documentation/ficha.md).
# Inputs:  data/final/masterdata.rds
# Outputs: outputs/graphs/graf1-labor-market.html y .png,
#   outputs/graphs/graf2-labor-market.html y .png
# ============================================================

# Paquetes que el script original ya tenía cargados en este punto, en el
# mismo orden, para conservar qué función enmascara a cuál (plyr y dplyr).

library(tidyverse)
library(outliers)
library(reshape2)
library(lubridate)
library(plotly)
library(plm)
library(rvest)
library(plyr)
library(DescTools)

masterdata <- readRDS("data/final/masterdata.rds")
masterdata <- pdata.frame(masterdata, index = c("RUC", "year"))

dir.create("outputs/graphs", recursive = TRUE, showWarnings = FALSE)

#Graphics
 
#Para hacer gr?ficos, ejecutar c?digo hasta la linea 600 y luego "Graphics"
 library(dygraphs)
 library(dplyr)
 library(DescTools)
 #masterdata <-read.csv(file = 'masterdata1.csv') #original data

 # graph <- masterdata %>%
 # select(year,cargassociales,sueldossalariosyasimila,gastosdepersonal)%>%#,cargassocialesact,sueldossalariosyasimilaact,gastosdepersonalact
 #   group_by(year)%>%
 #  summarise_each(list(sum))%>%
 # mutate(lnSSCgr=log(cargassociales/dplyr::lag (cargassociales,1)),
 #        lnWAGEgr= log(sueldossalariosyasimila / dplyr::lag(sueldossalariosyasimila,1)),
 #        lnWAGCgr= log(gastosdepersonal / dplyr::lag(gastosdepersonal,1)),
 #        wlnSSCgr = DescTools::Winsorize(lnSSCgr,val = quantile(lnSSCgr,probs = c(0.05, 0.95),na.rm = T)),
 #         wlnWAGEgr = DescTools::Winsorize(lnWAGEgr,val = quantile(lnWAGEgr,probs = c(0.05, 0.95),na.rm = T)),
 #        wlnWAGCgr = DescTools::Winsorize(lnWAGCgr,val = quantile(lnWAGCgr,probs = c(0.05, 0.95),na.rm = T))
          #)
  graph <- masterdata %>%
    as.data.frame() %>%
    select(year, cargassociales, sueldossalariosyasimila, gastosdepersonal) %>%
    mutate(year = as.numeric(as.character(year))) %>%
    group_by(year) %>%
    dplyr::summarise(
      dplyr::across(everything(), sum),
      .groups = "drop"
    ) %>%
    arrange(year) %>%
    mutate(
      lnSSCgr = log(cargassociales / dplyr::lag(cargassociales)),  # <- fuerza el lag correcto
      lnWAGEgr = log(sueldossalariosyasimila / dplyr::lag(sueldossalariosyasimila)),
      lnWAGCgr = log(gastosdepersonal / dplyr::lag(gastosdepersonal)),
      wlnSSCgr = Winsorize(lnSSCgr, val = quantile(lnSSCgr, probs = c(0.05, 0.95), na.rm = TRUE)),
      wlnWAGEgr = Winsorize(lnWAGEgr, val = quantile(lnWAGEgr, probs = c(0.05, 0.95), na.rm = TRUE)),
      wlnWAGCgr = Winsorize(lnWAGCgr, val = quantile(lnWAGCgr, probs = c(0.05, 0.95), na.rm = TRUE))
    )

  #WAGE 
 graphwage <- graph%>%
   filter(year != 2019) %>%
   select(lnWAGEgr)  
 
 tsdatos1 <- ts(graphwage,start = c(2011,1),frequency = 1)
 
 dygraph(tsdatos1)

 #veamos las anotaciones y regiones de sombreado
 
 graficodinamico1 <- dygraph(tsdatos1,main="% CRECIMIENTO DE SALARIOS",
                            xlab ="Periodo",
                            ylab = "Crecimiento") %>%
   dyOptions(fillGraph = T,fillAlpha = 0.04,
             drawPoints = T,pointSize = 3,
             pointShape = "star",gridLineColor = "blue")%>%
   dyHighlight(highlightCircleSize = 8,
               highlightSeriesBackgroundAlpha = 1,hideOnMouseOut = F,
               highlightSeriesOpts = list(strokeWidth = 3))%>%
   dyRangeSelector()%>%
   dyAnnotation("2016-03-28",text = "IE",tooltip = "Reforma laboral")%>%
   dyShading(from = "2011-01-01", to = "2016-03-27",color = "#E0FFFF")%>%
   dyShading(from = "2016-04-28", to = "2019-12-31",color = "#e7e1ef")%>%
   dyEvent("2016-03-28","inicio recesivo",labelLoc = "top")
 
 graficodinamico1

 #SSC
 graphssc <- graph%>%
   select(lnSSCgr)  
 
 tsdatos2 <- ts(graphssc,start = c(2011,1),frequency = 1)
 
 dygraph(tsdatos2)
 
 #veamos las anotaciones y regiones de sombreado
 
 graficodinamico2 <- dygraph(tsdatos2,main="% Crecimiento de seguridad social",
                             xlab ="Periodo",
                             ylab = "Crecimiento") %>%
   dyOptions(fillGraph = T,fillAlpha = 0.04,
             drawPoints = T,pointSize = 3,
             pointShape = "star",gridLineColor = "blue")%>%
   dyHighlight(highlightCircleSize = 8,
               highlightSeriesBackgroundAlpha = 1,hideOnMouseOut = F,
               highlightSeriesOpts = list(strokeWidth = 3))%>%
   dyRangeSelector()%>%
   dyAnnotation("2016-03-28",text = "IE",tooltip = "Reforma laboral")%>%
   dyShading(from = "2011-01-01", to = "2016-03-27",color = "#E0FFFF")%>%
   dyShading(from = "2016-04-28", to = "2019-12-31",color = "#e7e1ef")%>%
   dyEvent("2016-03-28","inicio recesivo",labelLoc = "top")
 
 graficodinamico2
 
 #WAGC (total labor costs)
 graphwagc <- graph%>%
   filter(year != 2019) %>%
   select(lnWAGCgr)  
 
 tsdatos3 <- ts(graphwagc,start = c(2011,1),frequency = 1)
 
 dygraph(tsdatos3)
 
 #veamos las anotaciones y regiones de sombreado
 
 graficodinamico3 <- dygraph(tsdatos3,main="% CRECIMIENTO DE COSTE LABORAL TOTAL",
                             xlab ="Periodo",
                             ylab = "Crecimiento") %>%
   dyOptions(fillGraph = T,fillAlpha = 0.04,
             drawPoints = T,pointSize = 3,
             pointShape = "star",gridLineColor = "blue")%>%
   dyHighlight(highlightCircleSize = 8,
               highlightSeriesBackgroundAlpha = 1,hideOnMouseOut = F,
               highlightSeriesOpts = list(strokeWidth = 3))%>%
   dyRangeSelector()%>%
   dyAnnotation("2016-03-28",text = "IE",tooltip = "Reforma laboral")%>%
   dyShading(from = "2011-01-01", to = "2016-03-27",color = "#E0FFFF")%>%
   dyShading(from = "2016-04-28", to = "2019-12-31",color = "#e7e1ef")%>%
   dyEvent("2016-03-28","inicio recesivo",labelLoc = "top")

 graficodinamico3

 #Print graphics
 library(webshot)
 library(htmlwidgets)
 library(dygraphs)
 
 saveWidget(graficodinamico1,file ="outputs/graphs/graf1-labor-market.html", selfcontained = TRUE, libdir = NULL)
 webshot(url = "outputs/graphs/graf1-labor-market.html",file="outputs/graphs/graf1-labor-market.png") 
 
 saveWidget(graficodinamico3,file ="outputs/graphs/graf2-labor-market.html", selfcontained = TRUE, libdir = NULL)
 webshot(url = "outputs/graphs/graf2-labor-market.html",file="outputs/graphs/graf2-labor-market.png") 

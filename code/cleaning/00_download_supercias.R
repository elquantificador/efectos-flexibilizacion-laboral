# ============================================================
# Descargar los estados financieros de SUPERCIAS
# Author: José Luis Solá
# Purpose: Descargar y descomprimir los estados financieros de las empresas
#   (2011 a 2019) del portal de mercado de valores de la Superintendencia
#   de Compañías. Código del autor; en la adaptación a la plantilla solo
#   cambiaron las rutas.
# Inputs:  https://mercadodevalores.supercias.gob.ec/reportes/zip/
# Outputs: data/raw/estadosFinancieros_AAAA.zip y data/raw/balances_AAAA_N.txt
# ============================================================

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)


##Data scrapping
#Downloading link
url2019<-"https://mercadodevalores.supercias.gob.ec/reportes/zip/estadosFinancieros_2019.zip"
url2018<-"https://mercadodevalores.supercias.gob.ec/reportes/zip/estadosFinancieros_2018.zip"
url2017<-"https://mercadodevalores.supercias.gob.ec/reportes/zip/estadosFinancieros_2017.zip"
url2016<-"https://mercadodevalores.supercias.gob.ec/reportes/zip/estadosFinancieros_2016.zip"
url2015<-"https://mercadodevalores.supercias.gob.ec/reportes/zip/estadosFinancieros_2015.zip"
url2014<-"https://mercadodevalores.supercias.gob.ec/reportes/zip/estadosFinancieros_2014.zip"
url2013<-"https://mercadodevalores.supercias.gob.ec/reportes/zip/estadosFinancieros_2013.zip"
url2012<-"https://mercadodevalores.supercias.gob.ec/reportes/zip/estadosFinancieros_2012.zip"
url2011<-"https://mercadodevalores.supercias.gob.ec/reportes/zip/estadosFinancieros_2011.zip"

# Un plazo mayor evita que la descarga de cada zip se corte a los 60 segundos
options(timeout = 600)

#To store zip in folder
download.file(url2019,"data/raw/estadosFinancieros_2019.zip", mode = "wb")
download.file(url2018,"data/raw/estadosFinancieros_2018.zip", mode = "wb")
download.file(url2017,"data/raw/estadosFinancieros_2017.zip", mode = "wb")
download.file(url2016,"data/raw/estadosFinancieros_2016.zip", mode = "wb")
download.file(url2015,"data/raw/estadosFinancieros_2015.zip", mode = "wb")
download.file(url2014,"data/raw/estadosFinancieros_2014.zip", mode = "wb")
download.file(url2013,"data/raw/estadosFinancieros_2013.zip", mode = "wb")
download.file(url2012,"data/raw/estadosFinancieros_2012.zip", mode = "wb")
download.file(url2011,"data/raw/estadosFinancieros_2011.zip", mode = "wb")

#Decompress zip
unzip("data/raw/estadosFinancieros_2019.zip", exdir = "data/raw")
unzip("data/raw/estadosFinancieros_2018.zip", exdir = "data/raw")
unzip("data/raw/estadosFinancieros_2017.zip", exdir = "data/raw")
unzip("data/raw/estadosFinancieros_2016.zip", exdir = "data/raw")
unzip("data/raw/estadosFinancieros_2015.zip", exdir = "data/raw")
unzip("data/raw/estadosFinancieros_2014.zip", exdir = "data/raw")
unzip("data/raw/estadosFinancieros_2013.zip", exdir = "data/raw")
unzip("data/raw/estadosFinancieros_2012.zip", exdir = "data/raw")
unzip("data/raw/estadosFinancieros_2011.zip", exdir = "data/raw")

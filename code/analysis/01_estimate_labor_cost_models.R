# ============================================================
# Estimar los modelos de panel del coste laboral
# Author: José Luis Solá
# Purpose: Estimar los modelos de efectos fijos y aleatorios del
#   crecimiento de salarios, seguridad social y coste laboral, correr los
#   diagnósticos y exportar la tabla con errores estándar robustos. Código
#   del autor; en la adaptación a la plantilla solo cambiaron las rutas.
# Inputs:  data/final/masterdata.rds
# Outputs: outputs/tables/Tablas_EQ.txt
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

dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

library(plm) #Linear model for panel data
masterdata<-pdata.frame(masterdata,index = c("RUC","year"))

#Exploratory Data Analysis

#Correlation analysis

library(GGally)
library(Hmisc)

#rcorr(as.matrix(masterdata[,c(29:47,54:68)]))

# Check correlations (as scatterplots), distribution and print corrleation coefficient 
#ggpairs(masterdata[,c(45,54,57:66)], title="correlogram with ggpairs()") 

#ggpairs(masterdata, columns = c(45,54,57:66), ggplot2::aes(colour=REF2016)) 

##Models selection
library(lmtest)
library(sandwich)
library(stargazer)
library(foreign)

#Proposed Models
#WAGC (Costes salariales)

#note:
#if we are using using xtreg fixed effects in either vce cluster or robust, then they are the same.
#If we specify -xtreg, fe vce(robust)-, Stata re-interprets that to -xtreg, fe vce(cluster panelvar).
#The -vce(robust)- requires that observations be independent in order for it to be valid,
#whereas vce(cluster groupvar) accommodates and adjusts for correlation of observations within values of groupvar.
#vce(robust) uses the robust or sandwich estimator of variance

#Info:
#https://data.princeton.edu/wws509/r/robust
#https://www.econometrics-with-r.org/rwpd.html
#https://www.princeton.edu/~otorres/Panel101R.pdf

# wlnWAGCgr wlnREVgr wREF2010lnREVgr wREF2012lnREVgr wREVNUMEMPL wTAtREV wWAGETSALE wDEBTTA wPPETOTA wROAt wlnTA GDPGR  i.NACE2di , fe vce(robust)
#sum(is.na(masterdata$RUC))
#masterdata<-masterdata[!is.na(masterdata$RUC), ]
# Estimate the fixed effects regression with plm()

wlnWAGEgrfe <- plm(wlnWAGEgr ~  wlnREVgr + REF2016 + wREF2016lnREVgr + wTAtREV + wWAGETSALE + wDEBTTA +
                  wPPETOTA + wROA + wlnTA + GDPGR, 
                    data = masterdata[!is.na(masterdata$RUC) & masterdata$year %in% c(2011,2012,2013,2014,2015,2016,2017,2018,2019), ],
                    index = c("RUC", "year"), 
                    model = "within")

wlnSSCgrfe <- plm(wlnSSCgr ~ wTAtREV + wWAGETSALE + wDEBTTA + wPPETOTA + wROA +
                   wlnTA + GDPGR + wlnWAGEgr + REF2016 + wREF2016lnWAGEgr, 
                  data =  masterdata[!is.na(masterdata$RUC) & masterdata$year %in% c(2011,2012,2013,2014,2015,2016,2017,2018,2019), ],
                   index = c("RUC", "year"), 
                   model = "within")

wlnWAGCgrfe <- plm(wlnWAGCgr ~  wlnREVgr + REF2016 + wREF2016lnREVgr + wTAtREV + wWAGETSALE + wDEBTTA +
                    wPPETOTA + wROA + wlnTA + GDPGR, 
                   data = masterdata[!is.na(masterdata$RUC) & masterdata$year %in% c(2011,2012,2013,2014,2015,2016, 2017,2018,2019), ],
                   index = c("RUC", "year"), 
                   model = "within")

# Estimate the random effects regression with plm()
wlnWAGEgrre <- plm(wlnWAGEgr ~  wlnREVgr + REF2016 + wREF2016lnREVgr + wTAtREV + wWAGETSALE + wDEBTTA +
                    wPPETOTA + wROA + wlnTA + GDPGR, 
                   data = masterdata[!is.na(masterdata$RUC) & masterdata$year %in% c(2011,2012,2013,2014,2015,2016,2017,2018,2019), ],
                   index = c("RUC", "year"), 
                   model = "random",
                  random.method = "walhus")

wlnSSCgrre <- plm(wlnSSCgr ~ wTAtREV + wWAGETSALE + wDEBTTA + wPPETOTA + wROA +
                    wlnTA + GDPGR + wlnWAGEgr + REF2016 + wREF2016lnWAGEgr, 
                  data = masterdata[!is.na(masterdata$RUC) & masterdata$year %in% c(2011,2012,2013,2014,2015,2016,2017,2018,2019), ],
                  index = c("RUC", "year"), 
                  model = "random",
                  random.method = "walhus")

wlnWAGCgrre <- plm(wlnWAGCgr ~  wlnREVgr + REF2016 + wREF2016lnREVgr + wTAtREV + wWAGETSALE + wDEBTTA +
                     wPPETOTA + wROA + wlnTA + GDPGR, 
                   data = masterdata[!is.na(masterdata$RUC) & masterdata$year %in% c(2011,2012,2013,2014,2015,2016,2017,2018,2019), ],
                   index = c("RUC", "year"), 
                   model = "random",
                   random.method = "walhus")

#Original coefficients
coeftest(wlnWAGEgrfe)
coeftest(wlnSSCgrfe)
coeftest(wlnWAGCgrfe)

coeftest(wlnWAGEgrre)
coeftest(wlnSSCgrre)
coeftest(wlnWAGCgrre)

summary(wlnWAGEgrfe)
summary(wlnSSCgrfe)
summary(wlnWAGCgrfe)

summary(wlnWAGEgrre)
summary(wlnSSCgrre)
summary(wlnWAGCgrre)

#Plotting variables of interest
library(reshape2)
library(ggplot2)

pre <- masterdata[,c(1,8:31)] 
pre <- masterdata[,c(1,8:31)] %>%
  select(everything())%>%
   group_by(year)%>%
  summarise_each(list(sum))

pre <- melt(pre,id.vars = "year")

ggplot(pre,aes(x=year,y=value,group=variable))+
  geom_area(aes(color=variable,fill=variable),alpha=0.2)+
  theme(legend.position = "bottom")+theme_minimal()

ggplot(data = pre, aes(x = year, y = value)) +
  geom_line(aes(group = '')) +
  facet_wrap(facets = vars(variable))+facet_wrap(variable ~ .,scales="free" )


#Diagnostics
library(tseries)

 #Displaying the fixed effects (constants for each firm)
 fixef(wlnWAGEgrfe)
 summary(fixef(wlnWAGEgrfe))
 
 #Running a hausman test comparing random and fixed effects
 #the null hypothesis is that the preferred model is random effects
 phtest(wlnWAGEgrfe, wlnWAGEgrre)
 phtest(wlnSSCgrfe, wlnSSCgrre)
 phtest(wlnWAGCgrfe, wlnWAGCgrre)
 
 #Testing time-fixed effects
 #The null is that no time-fixed effects needed
 plmtest(wlnWAGEgrfe, c("time"), type=("bp"))
 
 #Testing for cross-sectional dependence
 #The null hypothesis is that residuals across entities are not correlated.
 pcdtest(wlnWAGEgrfe, test = c("lm"))
 pcdtest(wlnWAGEgrfe, test = c("cd"))
 
 #Testing for serial correlation (Autocorrelation)
 #The null hypothesis is that there is not serial correlation.
 pbgtest(wlnWAGEgrfe)
 
 #Testing for unit roots/stationarity
 #The null hypothesis is that the series has a unit root (non-stationary)
 adf.test(masterdata$wlnWAGEgr, k=2)

 #Testing for heteroskedasticity
 #The null hypothesis for the Breusch-Pagan test is homoskedasticity.
 bptest( wlnWAGEgr ~  wlnREVgr + REF2016 + wREF2016lnREVgr + wTAtREV + wWAGETSALE + wDEBTTA +
           wPPETOTA + wROA + wlnTA + GDPGR, 
         data = masterdata, studentize=F)
 
 #Controlling for heteroskedasticity:
 #print summary using robust standard errors
 #heteroskedasticity-robust standard errors
 #Controlling for heteroskedasticity: Robust covariance matrix estimation (Sandwich estimator)
 
 coeftest(wlnWAGEgrfe, vcov. = vcovHC, type = "HC0")
 coeftest(wlnSSCgrfe, vcov. = vcovHC, type = "HC0")
 coeftest(wlnWAGCgrfe, vcov. = vcovHC, type = "HC0")
 
 coeftest(wlnWAGEgrre, vcov. = vcovHC, type = "HC0")
 coeftest(wlnSSCgrre, vcov. = vcovHC, type = "HC0")
 coeftest(wlnWAGCgrre, vcov. = vcovHC, type = "HC0")

 qqnorm(residuals(wlnWAGEgrfe), ylab = 'Residuals')
 qqline(residuals(wlnWAGEgrfe))
 hist(residuals(wlnWAGEgrfe), xlab = 'Residuals')
 plot( residuals(wlnWAGEgrfe))
 
 #Predicted values
 pred <- predict(wlnWAGEgrfe)
 plot(residuals(wlnWAGEgrfe))
 masterdata$wlnWAGEgr - residuals(wlnWAGEgrfe)
 resid(wlnWAGEgrfe)

require(lattice)
xyplot(resid(wlnWAGEgrfe) ~ RUC, data=masterdata)

#Relationship between variables: the effect of independent variable on dependent variable
with(masterdata, plot(wlnREVgr, wlnWAGEgr,
                      main = 'wlnWAGEgr vs. wlnREVgr'))

#Residuals vs. Fitted
par(bg = '#eeeeee')
fitted.values <-as.numeric(masterdata$wlnWAGEgr - residuals(wlnWAGEgrfe))
plot(fitted.values, residuals(wlnWAGEgrfe),
     bty = 'n', xlab = 'Fitted Values', ylab = 'Residuals',
     main = 'Residuals vs. Fitted')
abline(h = 0, col = 'red', lty = 'dashed')

#panel plot
#check variables

 #Summary

 # gather clustered standard errors in a list
 rob_se <- list(sqrt(diag(vcovHC(wlnWAGEgrfe, type = "HC0"))),
                sqrt(diag(vcovHC(wlnWAGEgrre, type = "HC0"))),
               # sqrt(diag(vcovHC(wlnSSCgrfe, type = "HC0"))),
                #sqrt(diag(vcovHC(wlnSSCgrre, type = "HC0"))),
                sqrt(diag(vcovHC(wlnWAGCgrfe, type = "HC0"))),
                sqrt(diag(vcovHC(wlnWAGCgrre, type = "HC0"))))

  # generate the table
 stargazer(wlnWAGEgrfe,wlnWAGEgrre,wlnWAGCgrfe,wlnWAGCgrre, 
           digits = 3,
           header = FALSE,
           type = "text", 
           se = rob_se,out = "outputs/tables/Tablas_EQ.txt",
           title = "Linear Panel Regression Models of Labor Cost Reductions Due to Labor Flexibilization",
           model.numbers = FALSE,
           column.labels = c("(fe)","(re)","(fe)","(re)"))


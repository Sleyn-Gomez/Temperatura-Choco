###############################################################
# Universidad Nacional de Colombia
#
# Tema:
# Modelación geoestadística de la temperatura superficial
# en el departamento del Chocó mediante kriging universal.
###############################################################


###############################################################
# 1. Instalación y carga de paquetes
###############################################################

# Paquetes necesarios para reproducir la investigación
paquetes <- c(
  "ncdf4",
  "tidyverse",
  "terra",
  "ggplot2",
  "geodata",
  "sf",
  "gstat"
)

# Identificar paquetes que no están instalados
paquetes_faltantes <- paquetes[
  !paquetes %in% installed.packages()[, "Package"]
]

# Instalar únicamente los paquetes faltantes
if (length(paquetes_faltantes) > 0) {
  install.packages(
    paquetes_faltantes,
    repos = "https://cloud.r-project.org"
  )
}

# Cargar librerías
library(ncdf4)
library(tidyverse)
library(terra)
library(ggplot2)
library(geodata)
library(sf)
library(gstat)


#--------------------------------------------------------------
# ESTILO GRÁFICO DEL PROYECTO
#--------------------------------------------------------------

tema_proyecto <- function() {
  theme_minimal(base_size = 12) +
    theme(
      plot.title = element_text(
        face = "bold",
        size = 14,
        hjust = 0
      ),
      plot.subtitle = element_text(
        size = 10,
        color = "grey35"
      ),
      axis.title = element_text(size = 11),
      legend.title = element_text(size = 10),
      legend.text = element_text(size = 9),
      panel.grid.minor = element_blank(),
      plot.margin = margin(12, 12, 12, 12)
    )
}

###############################################################
# 2. Organizar datos
###############################################################

#--------------------------------------------------------------
# 2.1 Lectura y preparación de los datos
#--------------------------------------------------------------

# Abrir archivo NetCDF
nc <- nc_open("temperatura.nc")

# Extraer variables
lon <- ncvar_get(nc, "longitude")
lat <- ncvar_get(nc, "latitude")
temp <- ncvar_get(nc, "t2m")

# Verificar dimensiones
dim(temp)
length(lon)
length(lat)

# Crear base de datos
datos <- expand.grid(
  lon = lon,
  lat = lat
)

# Convertir Kelvin a Celsius
datos$temp <- as.vector(temp) - 273.15

# Cerrar archivo NetCDF
nc_close(nc)


#--------------------------------------------------------------
# 2.2 DELIMITACIÓN DEL ÁREA DE ESTUDIO
#--------------------------------------------------------------

# Cargar la delimitación geográfica utilizada
choco <- readRDS("choco.rds")

# Convertir observaciones a objeto espacial
datos_sf <- st_as_sf(
  datos,
  coords = c("lon", "lat"),
  crs = 4326,
  remove = FALSE
)

# Seleccionar observaciones dentro del Chocó
datos_choco <- st_filter(
  datos_sf,
  choco,
  .predicate = st_intersects
)

#--------------------------------------------------------------
# 2.3 VERIFICACIÓN DE OBSERVACIONES
#--------------------------------------------------------------

cat("Observaciones originales:", nrow(datos), "\n")
cat("Observaciones dentro del Chocó:",
    nrow(datos_choco), "\n")

# Verificar temperaturas faltantes
sum(is.na(datos_choco$temp))

#--------------------------------------------------------------
# 2.4 TRANSFORMACIÓN DE COORDENADAS
#--------------------------------------------------------------

# Transformar todas las observaciones a UTM 18N
datos_utm <- st_transform(
  datos_sf,
  32618
)

# Transformar el polígono del Chocó
choco_utm <- st_transform(
  choco,
  32618
)

# Obtener coordenadas proyectadas
coord <- st_coordinates(datos_utm)

# Incorporar coordenadas X e Y en metros
datos_utm$X <- coord[, 1]
datos_utm$Y <- coord[, 2]

# Verificar el conjunto final
cat("Observaciones para modelación:",
    nrow(datos_utm), "\n")

# Verificar estructura
head(st_drop_geometry(datos_utm))

# Verificar sistema de coordenadas
st_crs(datos_utm)$epsg

###############################################################
# 3. Estadística descriptiva y análisis exploratorio
###############################################################

#--------------------------------------------------------------
# 3.1 Estadísticos descriptivos
#--------------------------------------------------------------

estadisticos <- data.frame(
  Estadístico = c(
    "Número de observaciones",
    "Media (°C)",
    "Mediana (°C)",
    "Desviación estándar",
    "Varianza",
    "Coeficiente de variación (%)",
    "Mínimo (°C)",
    "Máximo (°C)",
    "Rango (°C)"
  ),
  Valor = c(
    nrow(datos),
    mean(datos$temp),
    median(datos$temp),
    sd(datos$temp),
    var(datos$temp),
    100 * sd(datos$temp) / mean(datos$temp),
    min(datos$temp),
    max(datos$temp),
    diff(range(datos$temp))
  )
)

estadisticos$Valor <- round(estadisticos$Valor, 2)
estadisticos


#--------------------------------------------------------------
# 3.2 Histograma
#--------------------------------------------------------------


graf_hist <- ggplot(
  datos,
  aes(x = temp)
) +
  geom_histogram(
    bins = 10,
    fill = "#377EB8",
    color = "white",
    linewidth = 0.4
  ) +
  labs(
    title = "Distribución de la temperatura del aire",
    subtitle = "133 observaciones ERA5 - Chocó y zonas circundantes",
    x = "Temperatura a 2 metros (°C)",
    y = "Frecuencia"
  ) +
  tema_proyecto()

graf_hist



#--------------------------------------------------------------
# 3.3 Diagrama de caja
#--------------------------------------------------------------


graf_caja <- ggplot(
  datos,
  aes(x = "", y = temp)
) +
  geom_boxplot(
    fill = "#78B4D6",
    color = "#245675",
    width = 0.3,
    outlier.color = "#C44E52",
    outlier.size = 2
  ) +
  labs(
    title = "Variabilidad de la temperatura del aire",
    subtitle = "Distribución y posibles valores atípicos",
    x = NULL,
    y = "Temperatura a 2 metros (°C)"
  ) +
  tema_proyecto() +
  theme(
    axis.text.x = element_blank(),
    axis.ticks.x = element_blank()
  )

graf_caja


#--------------------------------------------------------------
# 3.4 Distribución espacial 
#--------------------------------------------------------------

graf_espacial <- ggplot() +
  geom_sf(
    data = choco_utm,
    fill = "grey95",
    color = "grey30",
    linewidth = 0.65
  ) +
  geom_sf(
    data = datos_utm,
    aes(color = temp),
    size = 2.4,
    alpha = 0.95
  ) +
  scale_color_viridis_c(
    name = "Temperatura (°C)",
    option = "plasma"
  ) +
  coord_sf(datum = NA, expand = FALSE) +
  labs(
    title = "Distribución espacial de la temperatura",
    subtitle = "133 observaciones ERA5 en el Chocó y zonas circundantes",
    x = NULL,
    y = NULL
  ) +
  tema_proyecto() +
  theme(
    axis.text = element_blank(),
    axis.ticks = element_blank(),
    panel.grid = element_blank(),
    legend.position = "right"
  )

graf_espacial


###############################################################
# 4. EVALUACIÓN DE LA TENDENCIA ESPACIAL
###############################################################

# Modelo con media constante
modelo_constante <- lm(
  temp ~ 1,
  data = datos_utm
)

# Modelo con tendencia espacial
modelo_lineal <- lm(
  temp ~ X + Y,
  data = datos_utm
)

# Resumen del modelo
summary(modelo_lineal)

# Comparación de modelos
anova(modelo_constante, modelo_lineal)

# Obtener residuos
datos_utm$residuos <- residuals(modelo_lineal)

# Estadísticos de los residuos
summary(datos_utm$residuos)

#--------------------------------------------------------------
# 4.1 HISTOGRAMA DE LOS RESIDUOS
#--------------------------------------------------------------

graf_hist_residuos <- ggplot(
  st_drop_geometry(datos_utm),
  aes(x = residuos)
) +
  geom_histogram(
    bins = 10,
    fill = "#377EB8",
    color = "white",
    linewidth = 0.4
  ) +
  geom_vline(
    xintercept = 0,
    linetype = "dashed",
    color = "#C44E52",
    linewidth = 0.8
  ) +
  labs(
    title = "Distribución de los residuos",
    subtitle = "Modelo de tendencia espacial de la temperatura",
    x = "Residuo (°C)",
    y = "Frecuencia"
  ) +
  tema_proyecto()

graf_hist_residuos


#--------------------------------------------------------------
# 4.2 DISTRIBUCIÓN ESPACIAL DE LOS RESIDUOS
#--------------------------------------------------------------

# Límite simétrico de la escala
lim_res <- max(abs(datos_utm$residuos), na.rm = TRUE)

graf_mapa_residuos <- ggplot() +
  geom_sf(
    data = choco_utm,
    fill = "grey95",
    color = "grey30",
    linewidth = 0.65
  ) +
  geom_sf(
    data = datos_utm,
    aes(color = residuos),
    size = 2.4,
    alpha = 0.95
  ) +
  scale_color_gradient2(
    low = "#2166AC",
    mid = "white",
    high = "#B2182B",
    midpoint = 0,
    limits = c(-lim_res, lim_res),
    name = "Residuo (°C)"
  ) +
  coord_sf(datum = NA, expand = FALSE) +
  labs(
    title = "Distribución espacial de los residuos",
    subtitle = "Residuos del modelo de tendencia lineal",
    x = NULL,
    y = NULL
  ) +
  tema_proyecto() +
  theme(
    axis.text = element_blank(),
    axis.ticks = element_blank(),
    panel.grid = element_blank(),
    legend.position = "right"
  )

graf_mapa_residuos


###############################################################
# 5. ESTIMACIÓN DEL SEMIVARIOGRAMA EMPÍRICO
###############################################################

# Estimar semivariograma de los residuos
vg_emp <- variogram(
  residuos ~ 1,
  data = datos_utm
)

# Verificar resultados
print(vg_emp)

# Graficar semivariograma
plot(
  vg_emp,
  main = "Semivariograma empírico de los residuos",
  xlab = "Distancia (m)",
  ylab = "Semivarianza (°C²)"
)


###############################################################
# 6. AJUSTE DE MODELOS TEÓRICOS DE SEMIVARIOGRAMA
###############################################################
#--------------------------------------------------------------
# 6.1 Modelo esférico
#--------------------------------------------------------------

modelo_esf <- fit.variogram(
  vg_emp,
  vgm(
    psill = 4,
    model = "Sph",
    range = 110000,
    nugget = 0.5
  )
)
#--------------------------------------------------------------
# 6.2 Modelo exponencial
#--------------------------------------------------------------
modelo_exp <- fit.variogram(
  vg_emp,
  vgm(
    psill = 4,
    model = "Exp",
    range = 110000,
    nugget = 0.5
  )
)
#--------------------------------------------------------------
# 6.3 Modelo gaussiano
#--------------------------------------------------------------
modelo_gau <- fit.variogram(
  vg_emp,
  vgm(
    psill = 4,
    model = "Gau",
    range = 110000,
    nugget = 0.5
  )
)

#--------------------------------------------------------------
# 6.4 RESULTADOS DE LOS MODELOS
#--------------------------------------------------------------

print(modelo_esf)
print(modelo_exp)
print(modelo_gau)

#--------------------------------------------------------------
# 6.5 COMPARACIÓN MEDIANTE SSErr
#--------------------------------------------------------------

comparacion <- data.frame(
  Modelo = c("Esférico", "Exponencial", "Gaussiano"),
  SSErr = c(
    attr(modelo_esf, "SSErr"),
    attr(modelo_exp, "SSErr"),
    attr(modelo_gau, "SSErr")
  ),
  Convergencia = c(
    !isTRUE(attr(modelo_esf, "singular")),
    !isTRUE(attr(modelo_exp, "singular")),
    !isTRUE(attr(modelo_gau, "singular"))
  )
)

print(comparacion)

#--------------------------------------------------------------
# 6.6 GRÁFICAS DE LOS MODELOS
#--------------------------------------------------------------

plot(vg_emp, modelo_esf, main = "Modelo esférico")

plot(vg_emp, modelo_exp, main = "Modelo exponencial")

plot(vg_emp, modelo_gau, main = "Modelo gaussiano")



#--------------------------------------------------------------
# 6.7 REVISIÓN DEL AJUSTE GAUSSIANO
#--------------------------------------------------------------

# Diferentes valores iniciales

gau_1 <- fit.variogram(
  vg_emp,
  vgm(
    psill = 3.5,
    model = "Gau",
    range = 45000,
    nugget = 0.1
  )
)

gau_2 <- fit.variogram(
  vg_emp,
  vgm(
    psill = 3.5,
    model = "Gau",
    range = 65000,
    nugget = 0.4
  )
)

gau_3 <- fit.variogram(
  vg_emp,
  vgm(
    psill = 4,
    model = "Gau",
    range = 90000,
    nugget = 0.5
  )
)

# Comparar resultados
print(gau_1)
print(gau_2)
print(gau_3)

# Comparar errores
data.frame(
  Ajuste = c("Gaussiano 1",
             "Gaussiano 2",
             "Gaussiano 3"),
  SSErr = c(
    attr(gau_1, "SSErr"),
    attr(gau_2, "SSErr"),
    attr(gau_3, "SSErr")
  ),
  Singular = c(
    isTRUE(attr(gau_1, "singular")),
    isTRUE(attr(gau_2, "singular")),
    isTRUE(attr(gau_3, "singular"))
  )
)


#--------------------------------------------------------------
# 6.8 COMPARACIÓN GRÁFICA DE SEMIVARIOGRAMAS
#--------------------------------------------------------------


# Distancias para representar las curvas teóricas
distancias <- seq(
  0,
  max(vg_emp$dist),
  length.out = 300
)

# Calcular las curvas de los tres modelos ajustados
curvas <- dplyr::bind_rows(
  data.frame(
    distancia = distancias,
    semivarianza = variogramLine(
      modelo_esf,
      dist_vector = distancias
    )$gamma,
    Modelo = "Esférico"
  ),
  data.frame(
    distancia = distancias,
    semivarianza = variogramLine(
      modelo_exp,
      dist_vector = distancias
    )$gamma,
    Modelo = "Exponencial"
  ),
  data.frame(
    distancia = distancias,
    semivarianza = variogramLine(
      modelo_gau,
      dist_vector = distancias
    )$gamma,
    Modelo = "Gaussiano"
  )
)

# Gráfica comparativa
graf_semivariogramas <- ggplot() +
  
  # Semivariograma empírico
  geom_point(
    data = vg_emp,
    aes(x = dist / 1000, y = gamma),
    color = "black",
    size = 2.5
  ) +
  
  # Modelos teóricos
  geom_line(
    data = curvas,
    aes(
      x = distancia / 1000,
      y = semivarianza,
      color = Modelo,
      linetype = Modelo
    ),
    linewidth = 1
  ) +
  
  # Colores de los modelos
  scale_color_manual(
    name = "Modelo teórico",
    values = c(
      "Esférico" = "#2166AC",
      "Exponencial" = "#D95F02",
      "Gaussiano" = "#1B9E77"
    )
  ) +
  
  # Tipos de línea
  scale_linetype_manual(
    name = "Modelo teórico",
    values = c(
      "Esférico" = "solid",
      "Exponencial" = "dashed",
      "Gaussiano" = "dotdash"
    )
  ) +
  
  # Títulos y etiquetas
  labs(
    title = "Comparación de modelos de semivariograma",
    subtitle = "Semivariograma empírico de los residuos y modelos teóricos",
    x = "Distancia (km)",
    y = expression("Semivarianza (" * degree * C^2 * ")")
  ) +
  

  tema_proyecto() +
  theme(
    legend.position = "bottom"
  ) +
  guides(
    color = guide_legend(nrow = 1),
    linetype = guide_legend(nrow = 1)
  )

# Mostrar gráfica
graf_semivariogramas


comparacion <- data.frame(
  Modelo = c("Esférico", "Exponencial", "Gaussiano"),
  SSErr = c(
    attr(modelo_esf, "SSErr"),
    attr(modelo_exp, "SSErr"),
    attr(modelo_gau, "SSErr")
  ),
  Ajuste_singular = c(
    isTRUE(attr(modelo_esf, "singular")),
    isTRUE(attr(modelo_exp, "singular")),
    isTRUE(attr(modelo_gau, "singular"))
  )
)

print(comparacion)


###############################################################
# 7. CONSTRUCCIÓN DE LA MALLA DE PREDICCIÓN
###############################################################

# Crear malla regular de 10 km
malla <- st_make_grid(
  choco_utm,
  cellsize = 10000,
  what = "centers"
)

# Convertir malla a objeto sf
malla_sf <- st_sf(
  geometry = malla
)

# Conservar puntos dentro del Chocó
malla_pred <- st_filter(
  malla_sf,
  choco_utm,
  .predicate = st_within
)

# Verificar cantidad de puntos
nrow(malla_pred)

# Incorporar coordenadas X e Y
coord_pred <- st_coordinates(malla_pred)

malla_pred$X <- coord_pred[, 1]
malla_pred$Y <- coord_pred[, 2]

# Representar la malla
ggplot() +
  geom_sf(
    data = choco_utm,
    fill = NA,
    color = "black"
  ) +
  geom_sf(
    data = malla_pred,
    color = "blue",
    size = 0.5
  ) +
  labs(
    title = "Malla de predicción de 10 km"
  ) +
  theme_minimal()


###############################################################
# 8. PREDICCIÓN ESPACIAL MEDIANTE KRIGING UNIVERSAL
###############################################################

# Verificar que observaciones y malla tengan el mismo CRS
st_crs(datos_utm) == st_crs(malla_pred)

# Aplicar kriging universal
krig_temp <- krige(
  formula = temp ~ X + Y,
  locations = datos_utm,
  newdata = malla_pred,
  model = modelo_esf
)

#--------------------------------------------------------------
# 8.1 RESUMEN DE PREDICCIONES
#--------------------------------------------------------------

summary(krig_temp$var1.pred)

#--------------------------------------------------------------
# 8.2 VARIANZA DEL ERROR DE PREDICCIÓN
#--------------------------------------------------------------

summary(krig_temp$var1.var)

#--------------------------------------------------------------
# 8.3 PREPARAR RESULTADOS PARA LOS MAPAS
#--------------------------------------------------------------

krig_df <- cbind(
  st_drop_geometry(krig_temp),
  st_coordinates(krig_temp)
)

# Verificar resultados
head(krig_df)
nrow(krig_df)


###############################################################
# 9. VISUALIZACIÓN DE RESULTADOS (RECORTE AL POLÍGONO)
###############################################################

#--------------------------------------------------------------
# 9.0 CONSTRUIR CELDAS CUADRADAS Y RECORTARLAS AL CHOCÓ
#--------------------------------------------------------------

# Convertir resultados de kriging a objeto sf usando los centros
krig_sf <- st_as_sf(
  krig_df,
  coords = c("X", "Y"),
  crs = st_crs(choco_utm)
)

# Crear celdas cuadradas de 10 km x 10 km alrededor de cada centro
# (5 km hacia cada lado)
celdas_krig <- st_buffer(
  krig_sf,
  dist = 5000,
  endCapStyle = "SQUARE",
  joinStyle = "MITRE"
)

# Recortar las celdas exactamente al polígono del Chocó
celdas_krig_clip <- st_intersection(
  celdas_krig,
  choco_utm
)

#--------------------------------------------------------------
# 9.1 MAPA DE PREDICCIÓN ESPACIAL DE LA TEMPERATURA
#--------------------------------------------------------------

graf_pred_temp <- ggplot() +
  geom_sf(
    data = celdas_krig_clip,
    aes(fill = var1.pred),
    color = NA
  ) +
  geom_sf(
    data = choco_utm,
    fill = NA,
    color = "grey20",
    linewidth = 0.6
  ) +
  scale_fill_viridis_c(
    name = "Temperatura (°C)",
    option = "plasma"
  ) +
  coord_sf(datum = NA, expand = FALSE) +
  labs(
    title = "Predicción espacial de la temperatura",
    subtitle = "Kriging universal sobre una malla regular de 10 km",
    x = NULL,
    y = NULL
  ) +
  tema_proyecto() +
  theme(
    axis.text = element_blank(),
    axis.ticks = element_blank(),
    panel.grid = element_blank(),
    legend.position = "right"
  )

graf_pred_temp


#--------------------------------------------------------------
# 9.2 MAPA DE LA VARIANZA DEL ERROR DE PREDICCIÓN
#--------------------------------------------------------------

graf_varianza <- ggplot() +
  geom_sf(
    data = celdas_krig_clip,
    aes(fill = var1.var),
    color = NA
  ) +
  geom_sf(
    data = choco_utm,
    fill = NA,
    color = "grey20",
    linewidth = 0.6
  ) +
  scale_fill_viridis_c(
    name = expression("Varianza (" * degree * C^2 * ")"),
    option = "mako",
    direction = -1
  ) +
  coord_sf(datum = NA, expand = FALSE) +
  labs(
    title = "Varianza del error de predicción",
    subtitle = "Incertidumbre asociada a las estimaciones del kriging universal",
    x = NULL,
    y = NULL
  ) +
  tema_proyecto() +
  theme(
    axis.text = element_blank(),
    axis.ticks = element_blank(),
    panel.grid = element_blank(),
    legend.position = "right"
  )

graf_varianza




###############################################################
# 10. VALIDACIÓN CRUZADA DEL KRIGING UNIVERSAL
###############################################################
#--------------------------------------------------------------
# 10.1 Validación cruzada dejando uno fuera (LOOCV)
#--------------------------------------------------------------
cv_kriging <- krige.cv(
  formula = temp ~ X + Y,
  locations = datos_utm,
  model = modelo_esf,
  nfold = nrow(datos_utm)
)

# Verificar resultados
head(cv_kriging)
nrow(cv_kriging)


#--------------------------------------------------------------
# 10.2 EXTRAER RESULTADOS
#--------------------------------------------------------------

cv_df <- st_drop_geometry(cv_kriging)

# Error = observado - predicho
errores <- cv_df$observed - cv_df$var1.pred

# Error estandarizado
errores_est <- errores / sqrt(cv_df$var1.var)


#--------------------------------------------------------------
# 10.3 INDICADORES DE VALIDACIÓN
#--------------------------------------------------------------

ME <- mean(errores)

MAE <- mean(abs(errores))

RMSE <- sqrt(mean(errores^2))

MSE <- mean(errores^2)

# Media de los errores estandarizados
MSE_est <- mean(errores_est)

# Raíz del error cuadrático medio estandarizado
RMSSE <- sqrt(mean(errores_est^2))

# Resumen
indicadores_cv <- data.frame(
  Indicador = c(
    "ME",
    "MAE",
    "RMSE",
    "MSE",
    "Media del error estandarizado",
    "RMSSE"
  ),
  Valor = c(
    ME,
    MAE,
    RMSE,
    MSE,
    MSE_est,
    RMSSE
  )
)

print(indicadores_cv)


#--------------------------------------------------------------
# 10.4 GRÁFICO DE TEMPERATURAS OBSERVADAS VS. PREDICHAS
#--------------------------------------------------------------

graf_cv_observados <- ggplot(
  cv_df,
  aes(x = observed, y = var1.pred)
) +
  geom_point(
    color = "#377EB8",
    size = 2.3,
    alpha = 0.8
  ) +
  geom_abline(
    intercept = 0,
    slope = 1,
    linetype = "dashed",
    color = "#C44E52",
    linewidth = 0.8
  ) +
  coord_equal() +
  labs(
    title = "Temperaturas observadas y predichas",
    subtitle = "Validación cruzada LOOCV del kriging universal",
    x = "Temperatura observada (°C)",
    y = "Temperatura predicha (°C)"
  ) +
  tema_proyecto()

graf_cv_observados

#--------------------------------------------------------------
# 10.5 HISTOGRAMA DE ERRORES DE PREDICCIÓN
#--------------------------------------------------------------

graf_cv_errores <- ggplot(
  data.frame(error = errores),
  aes(x = error)
) +
  geom_histogram(
    bins = 12,
    fill = "#377EB8",
    color = "white",
    linewidth = 0.4
  ) +
  geom_vline(
    xintercept = 0,
    linetype = "dashed",
    color = "#C44E52",
    linewidth = 0.8
  ) +
  labs(
    title = "Distribución de los errores de predicción",
    subtitle = "Validación cruzada LOOCV del kriging universal",
    x = "Error observado - predicho (°C)",
    y = "Frecuencia"
  ) +
  tema_proyecto()

graf_cv_errores



#--------------------------------------------------------------
# 10.6 COMPARACIÓN PREDICTIVA DE MODELOS
#--------------------------------------------------------------

# Validación del modelo exponencial
cv_exp <- krige.cv(
  formula = temp ~ X + Y,
  locations = datos_utm,
  model = modelo_exp,
  nfold = nrow(datos_utm)
)

# Función para calcular indicadores
evaluar_cv <- function(cv) {
  
  error <- cv$observed - cv$var1.pred
  error_est <- error / sqrt(cv$var1.var)
  
  c(
    ME = mean(error),
    MAE = mean(abs(error)),
    RMSE = sqrt(mean(error^2)),
    RMSSE = sqrt(mean(error_est^2))
  )
}

# Comparar los dos modelos
comparacion_cv <- rbind(
  Esferico = evaluar_cv(cv_kriging),
  Exponencial = evaluar_cv(cv_exp)
)

print(round(comparacion_cv, 4))

###############################################################
# 11. INFORMACIÓN DE LA SESIÓN Y REPRODUCIBILIDAD
###############################################################

sessionInfo()

writeLines(
  capture.output(sessionInfo()),
  "sessionInfo.txt"
)

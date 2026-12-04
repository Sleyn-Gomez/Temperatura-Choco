
# Análisis geoestadístico y predicción espacial de la temperatura en el departamento del Chocó mediante kriging universal

## Autores

- Jeans Gomez
- Alexandra Guzman
- Juan Lobatón

**Universidad Nacional de Colombia**  
Facultad de Ciencias  
Departamento de Estadística  
Seminario de Estadística — 2026-II  
Grupo 03

## Descripción del proyecto

Esta investigación tuvo como propósito analizar la distribución espacial de la temperatura del aire a dos metros de altura en el departamento del Chocó, mediante técnicas geoestadísticas que permitieran caracterizar su dependencia espacial y obtener predicciones en ubicaciones sin observación directa.

El análisis comprendió la caracterización exploratoria de los datos, la evaluación de la tendencia espacial, la estimación del semivariograma empírico, el ajuste de modelos teóricos de dependencia espacial y la predicción mediante kriging universal, incluyendo la cuantificación de la incertidumbre y la evaluación del desempeño predictivo.

## Objetivos de la investigación

### Objetivo general

Analizar la distribución espacial de la temperatura a 2 metros de altura en el departamento del Chocó el 22 de mayo de 2026 a las 14:00 horas, mediante técnicas geoestadísticas que permitan caracterizar su dependencia espacial y obtener predicciones en ubicaciones sin observación directa.

### Objetivos específicos

1. Realizar un análisis exploratorio de la temperatura a 2 metros de altura en el área de estudio.
2. Evaluar la presencia de una tendencia espacial en la media de la temperatura.
3. Estimar el semivariograma empírico y ajustar modelos teóricos para caracterizar la dependencia espacial.
4. Obtener mapas de predicción de la temperatura y de la varianza del error de predicción mediante kriging universal.

## Datos utilizados

Los datos provienen del producto ERA5 Reanalysis, disponible a través del [Copernicus Climate Data Store (CDS)](https://cds.climate.copernicus.eu/).

| Característica | Descripción |
|---|---|
| Variable | Temperatura del aire a dos metros de altura (t2m) |
| Fecha | 22 de mayo de 2026 |
| Hora | 14:00 |
| Área de estudio | Departamento del Chocó, Colombia |
| Resolución espacial | 0,25° × 0,25° |
| Número de observaciones originales | 133 |
| Observaciones dentro del Chocó | 60 |
| Formato original | NetCDF (.nc) |
| Unidad original | Kelvin |
| Unidad utilizada en el análisis | Grados Celsius |
| Sistema de coordenadas original | WGS 84 (EPSG:4326) |
| Sistema de coordenadas proyectado | WGS 84 / UTM zona 18N (EPSG:32618) |
| Separación de la malla de predicción | 10 km |
| Número de ubicaciones de predicción | 478 |

La delimitación geográfica del departamento del Chocó se obtuvo mediante el paquete `geodata`, a partir de la información de GADM. El archivo `choco.rds` contiene la delimitación geográfica utilizada en el análisis.

Para la modelación geoestadística se conservaron las 133 observaciones disponibles, incluyendo aquellas ubicadas en las zonas circundantes al departamento.

## Estructura del repositorio

| Archivo o carpeta | Descripción |
|---|---|
| `Graficos/` | Gráficos y mapas generados durante la investigación. |
| `Scripts/Script.R` | Código completo del análisis estadístico y geoestadístico. |
| `temperatura.nc` | Datos originales de temperatura ERA5. |
| `choco.rds` | Delimitación geográfica utilizada en el análisis. |
| `Temperatura Choco.Rproj` | Archivo del proyecto de RStudio. |
| `sessionInfo.txt` | Información sobre las versiones de R y los paquetes utilizados. |
| `README.md` | Documentación e instrucciones de reproducción. |
| `.gitignore` | Configuración de exclusión de archivos temporales. |

## Requisitos de software

Para reproducir los resultados se requiere el lenguaje de programación R y se recomienda utilizar el entorno de desarrollo RStudio.

- R: https://www.r-project.org/
- RStudio: https://posit.co/download/rstudio-desktop/

Los paquetes utilizados en la investigación son:

| Paquete | Función |
|---|---|
| `ncdf4` | Lectura de archivos NetCDF. |
| `tidyverse` | Manipulación y organización de datos. |
| `terra` | Manejo de información espacial. |
| `ggplot2` | Elaboración de gráficos y mapas. |
| `geodata` | Obtención de información geográfica. |
| `sf` | Manipulación de objetos espaciales y transformación de coordenadas. |
| `gstat` | Estimación de semivariogramas, kriging y validación cruzada. |

El script incluye un procedimiento para identificar e instalar automáticamente los paquetes que no se encuentren disponibles.

Las versiones de R y de los paquetes utilizados durante la investigación pueden consultarse en el archivo `sessionInfo.txt`.

## Instrucciones para reproducir la investigación

1. Descargar el repositorio mediante la opción **Code > Download ZIP**.
2. Descomprimir el archivo descargado.
3. Abrir el archivo `Temperatura Choco.Rproj` en RStudio.
4. Abrir el archivo `Scripts/Script.R`.
5. Ejecutar el código completo de manera secuencial.

También es posible descargar directamente el proyecto desde el siguiente enlace:

[Descargar proyecto completo](https://github.com/Sleyn-Gomez/Temperatura-Choco/archive/refs/heads/main.zip)

Alternativamente, se puede ejecutar el análisis completo desde la consola de RStudio mediante:

```r
source("Scripts/Script.R", echo = TRUE, encoding = "UTF-8")
```

El directorio de trabajo debe corresponder a la carpeta principal del proyecto. Para verificarlo, se puede utilizar:

```r
getwd()
```

Los archivos de entrada se encuentran incluidos en el repositorio y se cargan mediante rutas relativas, por lo que no es necesario modificar las rutas del código.

Se requiere conexión a internet en caso de que sea necesario instalar paquetes de R.

Se recomienda ejecutar el código desde una sesión limpia de R para evitar dependencias de objetos previamente almacenados en el entorno de trabajo.

## Etapas del análisis estadístico

El archivo `Scripts/Script.R` se encuentra organizado en las siguientes etapas:

### 1. Instalación y carga de paquetes

Identificación e instalación de los paquetes requeridos para desarrollar el análisis estadístico y geoestadístico.

### 2. Organización de los datos

- Lectura del archivo NetCDF.
- Extracción de las variables de longitud, latitud y temperatura.
- Conversión de Kelvin a grados Celsius.
- Delimitación del área de estudio.
- Verificación de las observaciones.
- Transformación de coordenadas al sistema UTM zona 18N.

### 3. Estadística descriptiva y análisis exploratorio

- Cálculo de estadísticos descriptivos.
- Histograma de la temperatura.
- Diagrama de caja.
- Representación de la distribución espacial de las observaciones.

### 4. Evaluación de la tendencia espacial

- Ajuste de un modelo de media constante.
- Ajuste de un modelo de regresión lineal en función de las coordenadas espaciales.
- Comparación de modelos mediante análisis de varianza.
- Obtención y análisis de los residuos.

### 5. Estimación del semivariograma empírico

Caracterización de la estructura de dependencia espacial de los residuos obtenidos del modelo de tendencia.

### 6. Ajuste de modelos teóricos de semivariograma

- Modelo esférico.
- Modelo exponencial.
- Modelo gaussiano.
- Comparación mediante la suma de cuadrados de los errores del ajuste (SSErr).
- Revisión de ajustes singulares.
- Comparación gráfica de los modelos.

### 7. Construcción de la malla de predicción

Construcción de una malla regular con separación espacial de 10 km, conformada por 478 ubicaciones cuyos centros se encuentran dentro del departamento del Chocó.

### 8. Predicción espacial mediante kriging universal

Obtención de predicciones de temperatura y de las correspondientes varianzas del error de predicción, utilizando el modelo de semivariograma esférico.

### 9. Visualización de resultados

- Mapa de predicción espacial de la temperatura.
- Mapa de la varianza del error de predicción.
- Recorte de las celdas de predicción a los límites del departamento del Chocó.

### 10. Validación cruzada del kriging universal

Aplicación de validación cruzada dejando una observación fuera en cada iteración (LOOCV), manteniendo fijos los parámetros estimados de los semivariogramas.

Se calcularon los siguientes indicadores:

- Error medio (ME).
- Error absoluto medio (MAE).
- Error cuadrático medio (MSE).
- Raíz del error cuadrático medio (RMSE).
- Media del error estandarizado.
- Raíz del error cuadrático medio estandarizado (RMSSE).

Adicionalmente, se comparó el desempeño predictivo de los modelos esférico y exponencial.

### 11. Información de la sesión y reproducibilidad

Registro de la información de la sesión de R mediante la función `sessionInfo()` y almacenamiento de las versiones del software y los paquetes utilizados en el archivo `sessionInfo.txt`.

## Principales resultados

| Indicador | Resultado de referencia |
|---|---|
| Número de observaciones analizadas | 133 |
| Temperatura media | 28,37 °C |
| Temperatura mediana | 28,85 °C |
| Desviación estándar | 2,18 °C |
| Temperatura mínima | 22,36 °C |
| Temperatura máxima | 31,58 °C |
| Coeficiente de determinación del modelo de tendencia | 36,68 % |
| Modelo de semivariograma seleccionado | Esférico |
| Método de predicción | Kriging universal |
| Número de ubicaciones de predicción | 478 |
| RMSE de validación cruzada | 0,5756 °C |

Estos valores pueden utilizarse como referencia para verificar los resultados obtenidos al ejecutar el código.

## Reproducibilidad computacional

El repositorio fue creado con el propósito de facilitar la consulta, verificación y reproducción de los procedimientos estadísticos desarrollados durante la investigación.

Para favorecer la reproducibilidad se incorporaron:

- Los datos originales utilizados en el análisis.
- La delimitación geográfica del área de estudio.
- El código completo de R organizado por etapas.
- El archivo del proyecto de RStudio.
- Rutas relativas para la lectura de archivos.
- Un procedimiento de instalación automática de paquetes faltantes.
- El registro de las versiones de R y de los paquetes utilizados.
- Las representaciones gráficas generadas durante la investigación.
- Las instrucciones necesarias para ejecutar el análisis.

La incorporación de la delimitación geográfica utilizada permite ejecutar el análisis sin realizar nuevamente la descarga de los límites geográficos.

## Alcances y limitaciones

Los resultados se circunscriben al departamento del Chocó y a las condiciones de temperatura correspondientes al 22 de mayo de 2026 a las 14:00 horas.

La investigación permitió caracterizar la distribución espacial de la temperatura, evaluar su tendencia, modelar su estructura de dependencia espacial y obtener predicciones acompañadas de medidas de incertidumbre.

No se pretende generalizar los resultados a otros momentos temporales o regiones geográficas.

## Fuentes de información

- ERA5 Reanalysis — Copernicus Climate Data Store (CDS): https://cds.climate.copernicus.eu/
- GADM — Información de límites administrativos: https://gadm.org/

Los datos y la información geográfica están sujetos a las condiciones de uso y redistribución establecidas por sus respectivas fuentes.

## Repositorio del proyecto

https://github.com/Sleyn-Gomez/Temperatura-Choco

---

Universidad Nacional de Colombia  
Facultad de Ciencias  
Departamento de Estadística  
Seminario de Estadística — 2026-II

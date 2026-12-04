
## Requisitos de software

Para reproducir los resultados se requiere R y se recomienda utilizar RStudio.

Los paquetes utilizados en la investigación son:

- ncdf4
- tidyverse
- terra
- ggplot2
- geodata
- sf
- gstat

El script incluye un procedimiento para identificar e instalar automáticamente los paquetes que no se encuentren disponibles.

## Instrucciones para reproducir la investigación

1. Descargar el repositorio mediante la opción Code > Download ZIP.
2. Descomprimir el archivo descargado.
3. Abrir el archivo `Temperatura Choco.Rproj` en RStudio.
4. Abrir el archivo `Scripts/1.R`.
5. Ejecutar el código completo de manera secuencial.

El directorio de trabajo debe corresponder a la carpeta principal del proyecto.

También es posible ejecutar el análisis completo desde la consola de RStudio mediante:

```r
source("Scripts/1.R", echo = TRUE)
```

Los procedimientos permiten generar los resultados estadísticos, los mapas de predicción espacial, las medidas de incertidumbre y los indicadores de validación cruzada.

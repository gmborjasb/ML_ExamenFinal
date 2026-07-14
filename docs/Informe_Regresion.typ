// Configuración General del Documento (Typst)
#set document(title: "Informe - Machine Learning", author: ("Borjas Bernaola, Marcelo",))
#set page(
  paper: "a4",
  margin: (x: 2.5cm, top: 3cm, bottom: 2.5cm),
  header: align(right, text(8pt, fill: luma(120), font: ("IBM Plex Sans", "Arial", "sans-serif"))[Informe - Examen Final de Machine Learning]),
  footer: context {
    let page_number = counter(page).get().first()
    let total_pages = counter(page).final().first()
    if page_number >= 1 {
      align(center, text(9pt, fill: luma(80))[Página #page_number de #total_pages])
    }
  }
)
#set text(
  font: ("IBM Plex Sans", "Arial", "sans-serif"),
  size: 11pt,
  fill: rgb("#232F3E"),
  spacing: 120%
)
#set par(justify: true, leading: 0.7em)
#set heading(numbering: "1.1.")

// Estilos de Título y Subtítulos
#show heading: it => block(below: 1em)[
  #set text(weight: "bold", fill: rgb("#111827"))
  #let number = if it.numbering != none {
    counter(heading).display(it.numbering)
    h(0.4em, weak: true)
  }
  #if it.level == 1 {
    v(1.5em)
    text(16pt)[#number#it.body]
  } else if it.level == 2 {
    v(1em)
    text(13pt)[#number#it.body]
  } else {
    v(0.8em)
    text(11pt)[#number#it.body]
  }
]

// --- PORTADA ---
#align(center + horizon)[
  #v(-4em)
  #rect(width: 100%, stroke: rgb("#2B579A"), inset: 15pt, radius: 4pt)[
    #text(20pt, weight: "bold", fill: rgb("#232F3E"))[INFORME]
    #v(0.5em)
    #text(16pt, weight: "medium", fill: rgb("#2B579A"))[Modelo de Regresión: Predicción de Precios de Vivienda]
  ]
  
  #v(3em)
  #text(12pt, weight: "bold")[Examen Final - Machine Learning]
  #v(4em)
  
  #grid(
    columns: (auto, auto),
    row-gutter: 1.5em,
    column-gutter: 2em,
    align: (left, left),
    text(weight: "bold")[Autor:], [],
        "Borjas Bernaola, Marcelo", "202510059",
    text(weight: "bold")[Repositorio:], link("https://github.com/gmborjasb/ML_ExamenFinal")[https://github.com/gmborjasb/ML_ExamenFinal]
  )
  
  #v(8em)
  #text(10pt, fill: luma(100))[2026]
]

#pagebreak()


= Introducción y Selección del Dataset
El presente informe técnico expone el desarrollo completo de un modelo predictivo basado en el *California Housing Dataset*. Este conjunto de datos, extraído del censo estadounidense de 1990, recopila indicadores demográficos de diversos bloques censales en California, tales como: ingresos promedio, antigüedad de las viviendas, cantidad de habitaciones y coordenadas geoespaciales (latitud y longitud).

El problema identificado requiere un enfoque de *Regresión Continua*, dado que la variable objetivo (`MedHouseVal`) representa el valor económico medio de las viviendas. Al tratarse de predecir una cifra que puede variar en una escala infinita, las técnicas de regresión son el mecanismo adecuado para minimizar el margen de error.

== Descripción y Diccionario de Datos
Para comprender adecuadamente el modelo, se presenta a continuación la tabla con las columnas (variables o "features") que componen el conjunto de datos y que fueron utilizadas para el entrenamiento:

#align(center)[
#table(
  columns: (1.5fr, 4fr),
  inset: 7pt,
  align: (left, left),
  stroke: 0.5pt + luma(150),
  fill: (x, y) => if y == 0 { rgb("#EFEFEF") } else { none },
  [*Nombre de la Columna*], [*Descripción (Diccionario de Datos)*],
  [`MedInc`], [Ingreso medio de los hogares en el bloque censal (en decenas de miles de USD).],
  [`HouseAge`], [Edad mediana de las casas en el bloque.],
  [`AveRooms`], [Promedio de habitaciones totales por hogar.],
  [`AveBedrms`], [Promedio de dormitorios por hogar.],
  [`Population`], [Población total residente en el bloque censal.],
  [`AveOccup`], [Promedio de ocupantes por hogar.],
  [`Latitude`], [Coordenada geográfica de Latitud (Eje Y).],
  [`Longitude`], [Coordenada geográfica de Longitud (Eje X).],
  [`MedHouseVal`], [*Variable Objetivo (Target):* Valor mediano de la vivienda (en cientos de miles de USD).]
)
]

= Análisis Exploratorio de Datos (EDA)
Antes de construir el modelo, realizamos un examen riguroso de los datos para identificar anomalías y patrones ocultos.

== Análisis Geoespacial Inicial
Para entender la distribución territorial de los precios, ploteamos gráficamente las coordenadas de latitud y longitud. Este análisis comprobó empíricamente que la ubicación geográfica dicta fuertemente el valor de los inmuebles: las zonas costeras (especialmente cerca de Los Ángeles y San Francisco) muestran concentraciones rojizas que indican precios marcadamente superiores respecto a las zonas áridas del interior del estado.

#v(1em)
#align(center)[
  #image("../img/reg_4.png", width: 75%)
  #v(0.5em)
  #text(9pt, style: "italic", fill: luma(100))[Figura 1: Distribución Geoespacial del valor de las viviendas en California]
]
#v(1em)

== Distribución y Asimetría Univariada
En un segundo vistazo, analizamos individualmente cada variable. Observamos una fuerte asimetría en los datos demográficos: hay pocas zonas con poblaciones inmensas y muchas zonas con poblaciones pequeñas. Esta diferencia de escalas entre variables justificó nuestra decisión de aplicar escalado numérico posteriormente.

#v(1em)
#align(center)[
  #image("../img/reg_1.png", width: 85%)
  #v(0.5em)
  #text(9pt, style: "italic", fill: luma(100))[Figura 2: Histogramas univariados evidenciando la asimetría de distribución]
]
#v(1em)

== Identificación del Problema de "Capping"
Al graficar histogramas focalizados, detectamos la presencia de un fenómeno inusual: el *Capping* o "techo estadístico". El dataset original estableció límites máximos estrictos tanto para la edad de las viviendas (tope en 52 años) como para el precio de la vivienda (tope en \$500,001). Cualquier casa que costara más de medio millón de dólares fue anotada simplemente como la cifra límite. Esto representa un gran reto analítico, ya que el modelo será incapaz de aprender a tasar propiedades de ultra lujo por sobre este valor.

#v(1em)
#align(center)[
  #image("../img/reg_3.png", width: 85%)
  #v(0.5em)
  #text(9pt, style: "italic", fill: luma(100))[Figura 3: Histogramas mostrando los topes atípicos en los bordes superiores (Capping)]
]
#v(1em)

== Relación Bivariada (Ingresos vs Precio)
Para validar visualmente el impacto del factor económico, mapeamos el Ingreso Mediano (`MedInc`) frente al Precio de la Vivienda (`MedHouseVal`). Observamos una clara tendencia positiva lineal: a mayores ingresos, mayor el costo del inmueble. No obstante, en la parte superior del gráfico se vuelve a hacer extremadamente evidente la línea horizontal que representa el "techo" de los \$500,001.

#v(1em)
#align(center)[
  #image("../img/reg_6.png", width: 70%)
  #v(0.5em)
  #text(9pt, style: "italic", fill: luma(100))[Figura 4: Dispersión de Ingreso Mediano vs Precio de la Vivienda, evidenciando el límite censal superior]
]
#v(1em)

== Correlación y Multicolinealidad
Finalmente, analizamos cómo todas las variables se relacionan entre sí simultáneamente. La matriz de correlación ratificó que los "Ingresos Medios" (`MedInc`) son el factor dominante. Sin embargo, también detectamos una alta redundancia (multicolinealidad): la cantidad total de habitaciones crece al mismo ritmo que la cantidad de dormitorios y la población. Los algoritmos lineales clásicos suelen fallar cuando ocurre esta redundancia, impulsando nuestra decisión hacia algoritmos robustos basados en árboles.

#v(1em)
#align(center)[
  #image("../img/reg_5.png", width: 65%)
  #v(0.5em)
  #text(9pt, style: "italic", fill: luma(100))[Figura 5: Matriz de Correlación mostrando las relaciones numéricas de Pearson]
]
#v(1em)

= Modelamiento Predictivo y Comparativa

Para elegir la mejor solución, entrenamos cuatro modelos bajo las mismas condiciones. Para que la comparación fuera justa, todas las variables numéricas pasaron por un `StandardScaler`, igualando sus escalas y garantizando que el modelo no ignorara los datos pequeños.

== Resultados de la Competencia de Modelos
A continuación, se presenta la tabla detallada con los resultados del margen de error cuadrático (RMSE), el error absoluto en dólares (MAE) y la capacidad de explicación del modelo ($R^2$):

#align(center)[
#table(
  columns: (3fr, 2fr, 2fr, 2fr, 2fr),
  inset: 8pt,
  align: (left, center, center, center, center),
  stroke: 0.5pt + luma(150),
  fill: (x, y) => if y == 0 { rgb("#EFEFEF") } else { none },
  [*Modelo*], [*RMSE*], [*MAE*], [*$R^2$*], [*Tiempo (s)*],
  [Regresión Lineal], [70,325.47], [51,574.83], [0.6279], [0.00s],
  [Red Neuronal Inicial], [73,431.29], [53,934.50], [0.5944], [3.79s],
  [Random Forest], [50,935.04], [33,022.59], [0.8048], [3.06s],
  [*XGBoost*], [*49,751.90*], [*32,794.75*], [*0.8138*], [*0.14s*]
)
]

Para ilustrar mejor estas diferencias, comparamos visualmente tanto los Errores (RMSE y MAE) como la precisión global ($R^2$):

#grid(
  columns: (1fr, 1fr),
  gutter: 1cm,
  [
    #image("../img/reg_7.png", width: 100%)
    #align(center)[#text(8pt, style: "italic")[Figura 6: Errores RMSE y MAE por modelo (Más bajo es mejor)]]
  ],
  [
    #image("../img/reg_8.png", width: 100%)
    #align(center)[#text(8pt, style: "italic")[Figura 7: Coeficiente R2 por modelo (Más alto es mejor)]]
  ]
)
#v(1em)

= Optimización de Hiperparámetros (Tuning)

Al observar que XGBoost fue el claro ganador por su rapidez y precisión (comprobado en las Figuras 6 y 7), decidimos potenciarlo aún más.

*Justificación del uso de `RandomizedSearchCV`:* 
Para mejorar un algoritmo, debemos ajustar su configuración interna (hiperparámetros). Si intentáramos probar absolutamente todas las combinaciones posibles (GridSearch clásico), la computadora habría colapsado evaluando miles de modelos, demorando horas. En su lugar, utilizamos una "Grilla de Búsqueda Aleatoria" (`RandomizedSearchCV`). Esta técnica explora inteligentemente opciones aleatorias dentro del espacio de configuraciones, logrando encontrar los ajustes casi perfectos en apenas unos segundos de procesamiento.

Tras la optimización, nuestro modelo XGBoost final logró reducir su error promedio absoluto (MAE) a **\$30,664** dólares, elevando su capacidad predictiva a un **82.83%** ($R^2$).

= Análisis Geoespacial del Error y Conclusiones Finales

Finalmente, mapeamos sobre la geografía de California dónde se estaba equivocando nuestro modelo optimizado. 

#v(1em)
#align(center)[
  #image("../img/reg_9.png", width: 75%)
  #v(0.5em)
  #text(9pt, style: "italic", fill: luma(100))[Figura 8: Mapa logarítmico demostrando que los grandes errores ocurren en las costas ricas]
]
#v(1em)

Tras la ejecución del ciclo analítico completo, extraemos las siguientes conclusiones fundamentales y verificables empíricamente:

1. *Impacto Crítico del Preprocesamiento:* El escalado estadístico demostró ser un paso arquitectónico absolutamente necesario. Sin estandarización, la masiva asimetría entre variables (ej. Ingresos en unidades vs Población en miles) habría impedido por completo la convergencia matemática de la Red Neuronal y distorsionado la Regresión Lineal.
2. *Superioridad del Gradient Boosting:* XGBoost resultó ser la herramienta algorítmica más robusta y precisa para esta matriz tabular. Superó ampliamente a los modelos lineales gracias a su capacidad intrínseca de capturar relaciones no lineales y su resistencia natural frente a la fuerte redundancia predictiva (multicolinealidad) descubierta en variables de densidad como Población y Dormitorios.
3. *Límite Cuestionable de Predicción (Capping):* Observamos claramente en nuestro diagrama de cajas (Figura 3) y en la gráfica de dispersión (Figura 4) que los creadores del dataset censuraron estadísticamente los datos, imponiendo un techo artificial en \$500,001. Nuestro modelo predice con excelencia las viviendas de rango intermedio y rural, pero falla sistemáticamente en zonas de gran lujo. Al nunca ser expuesto a muestras superiores durante su entrenamiento, el algoritmo es, por definición, "ciego" ante cifras mayores.
4. *Verificación Geoespacial Concluyente:* Al plotear gráficamente los errores predictivos sobre el mapa de coordenadas (Figura 8), comprobamos rigurosamente lo enunciado en la tercera conclusión: las divergencias (errores absolutos) más gigantescas se acumularon precisa y exclusivamente en los centros metropolitanos costeros (Los Ángeles y San Francisco), históricamente sometidos a una fuerte especulación inmobiliaria que rebasa fácilmente el techo censal de medio millón de dólares.


= Soluciones Alternativas y Futuras Implementaciones

Para elevar el rendimiento predictivo de este sistema a un nivel superior, se proponen las siguientes soluciones alternativas que podrían ser implementadas en iteraciones futuras:

1. *Eliminación de Censura de Datos (Capping):* La principal barrera del modelo fue el "techo" artificial de \$500,001. Una alternativa metodológica más rigurosa sería filtrar y eliminar estos registros anómalos del dataset antes del entrenamiento, o bien aplicar un modelo específico de imputación que logre estimar el verdadero valor de estas propiedades atípicas de lujo.
2. *Ingeniería de Características Geoespaciales Avanzadas:* En lugar de entregar Latitud y Longitud como variables crudas, se podría implementar un algoritmo de *Clustering* no supervisado (como K-Means) para agrupar automáticamente los vecindarios según su densidad. Alternativamente, podríamos crear nuevas variables calculando la "Distancia Euclidiana a centros económicos clave" (ej. distancia al centro de Los Ángeles o San Francisco), otorgándole al algoritmo un contexto espacial mucho más digerible.
3. *Ensamblaje de Modelos (Stacking Ensembles):* En lugar de depender exclusivamente de XGBoost, se podría construir un meta-modelo que fusione las predicciones de XGBoost, Random Forest y una Red Neuronal Profunda, ponderando la votación de cada uno para estabilizar el error frente a muestras de alto riesgo.

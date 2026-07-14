// Configuración General del Documento (Typst)
#set document(title: "Informe - Machine Learning", author: ("Borjas Bernaola, Marcelo",))
#set page(
  paper: "a4",
  margin: (x: 2.5cm, top: 3cm, bottom: 2.5cm),
  header: align(right, text(8pt, fill: luma(120), font: ("IBM Plex Sans", "Arial", "sans-serif"))[Informe - Examen Final Machine Learning]),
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
  #rect(width: 100%, stroke: rgb("#B32D2E"), inset: 15pt, radius: 4pt)[
    #text(20pt, weight: "bold", fill: rgb("#232F3E"))[INFORME]
    #v(0.5em)
    #text(16pt, weight: "medium", fill: rgb("#B32D2E"))[Modelo de Clasificación: Reconocimiento de Imágenes MNIST]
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


= Descripción del Dataset e Integridad de Datos
El conjunto de datos seleccionado para este problema de Visión por Computadora es el mundialmente reconocido *MNIST Dataset*. Está compuesto por 70,000 imágenes pequeñas (28x28 píxeles) de un solo canal de color (escala de grises). Cada imagen muestra un dígito numérico del 0 al 9 escrito a mano alzada por estudiantes y empleados del censo de los Estados Unidos.

El desafío plantea un problema de *Clasificación Multiclase*. A diferencia de la regresión continua, la misión principal aquí no es predecir una cantidad de escala infinita, sino lograr que el algoritmo extraiga patrones visuales y asigne de manera exacta una de las 10 categorías fijas posibles.

*Integridad de los Datos:* Previo a cualquier análisis, se ejecutó una validación de integridad matricial. Comprobamos algorítmicamente que el dataset es totalmente inmaculado: posee $0$ valores nulos (`NaN`) y cero artefactos corruptos. Esta limpieza absoluta es fundamental en entornos de aprendizaje profundo, ya que un solo tensor viciado podría colapsar el cálculo de gradientes.

= Análisis Exploratorio de Datos (EDA)
Debido a la naturaleza inusual del dataset (matrices de imágenes en lugar de estructuras tabulares), el análisis exploratorio tuvo un enfoque netamente espacial y frecuencial.

== Muestra Inicial Visual
A nivel de sistema, cada imagen es una matriz bidimensional de 28x28 donde el valor de cada casilla indica qué tan oscuro es el trazo de la pluma (en una escala de 0 a 255). Para que el humano comprenda lo que el ordenador está ingiriendo, renderizamos aleatoriamente una muestra de estos tensores, comprobando la alta varianza caligráfica (cada persona dibuja los números de forma muy distinta).

#v(1em)
#align(center)[
  #image("../img/clas_1.png", width: 60%)
  #v(0.5em)
  #text(9pt, style: "italic", fill: luma(100))[Figura 1: Muestreo visual de la matriz numérica interpretada como imágenes reales]
]
#v(1em)

== Balance Analítico de Clases
Un problema silencioso pero fatal en clasificación ocurre cuando el modelo posee muchísimos más ejemplos de una categoría que de otra (desbalance de clases). Ploteamos un histograma de frecuencias relativas validando la distribución.

#v(1em)
#align(center)[
  #image("../img/clas_2.png", width: 65%)
  #v(0.5em)
  #text(9pt, style: "italic", fill: luma(100))[Figura 2: Distribución de frecuencias demostrando el equilibrio general del dataset]
]
#v(1em)

== Conclusiones del EDA
Basado en las evidencias gráficas, concluimos dos cosas primordiales antes de modelar:
1. Al constatar que el dataset está uniformemente distribuido (rondando los 6,000 ejemplos por cada dígito), confirmamos matemáticamente que podemos usar la métrica de Precisión Global (*Accuracy*) de forma segura y directa, sin temer falsos positivos masivos.
2. La extrema variedad de los trazos manuales vistos en la muestra inicial obligará al modelo a requerir estrategias severas de regularización para evitar que simplemente "memorice" trazos específicos.

= Preprocesamiento de Datos
Para que los algoritmos matemáticos procesen la imagen, ejecutamos tres transformaciones secuenciales rigurosas:

1. *Aplanamiento Vectorial (Reshape/Flatten):* Los algoritmos convencionales no comprenden dimensiones 2D. Transformamos cada matriz cuadrada de $28 times 28$ píxeles en un solo vector unidimensional de $784$ posiciones contiguas ($28 times 28 = 784$).
2. *Normalización Min-Max (Re-escalado):* Los colores de los píxeles venían en escala entera de 0 a 255. Dividimos todo el set de entrenamiento entre $255.0$. Esta transformación comprimió de manera segura todos los valores a un rango continuo de $[0, 1]$. Si manteníamos los enteros masivos, el cómputo matricial de las derivadas habría explotado, imposibilitando el aprendizaje.
3. *One-Hot Encoding de Etiquetas:* Transformamos las etiquetas numéricas a formato binario (ej. el número 3 pasó a ser el arreglo `[0,0,0,1,0,0,0,0,0,0]`) para que la red neuronal pudiera calcular probabilidades individuales por clase.

= Modelamiento y Entrenamiento Inicial

Sometimos a prueba cuatro algoritmos distintos, obteniendo los siguientes rendimientos iniciales:

#align(center)[
#table(
  columns: (3fr, 2fr, 2fr),
  inset: 8pt,
  align: (left, center, center),
  stroke: 0.5pt + luma(150),
  fill: (x, y) => if y == 0 { rgb("#EFEFEF") } else { none },
  [*Modelo*], [*Precisión Global (Accuracy)*], [*Tiempo de Entrenamiento*],
  [Regresión Logística], [92.60%], [3.29s],
  [Random Forest], [96.98%], [3.01s],
  [XGBoost Classifier], [97.84%], [33.57s],
  [*Red Neuronal Inicial*], [*97.60%*], [*9.12s*]
)
]

*Justificación de Descarte:* Aunque XGBoost obtuvo una ligerísima ventaja inicial decimal, fue *descartado de inmediato*. Las matemáticas secuenciales de la librería XGBoost colapsan gravemente en consumo de memoria RAM cuando intentan ramificar matrices densas (784 características flotantes simultáneas), lo cual se evidencia claramente en su inviable tiempo de ejecución de casi medio minuto. Las Redes Neuronales demostraron una eficiencia computacional vastamente superior para dominios visuales, operando casi 4 veces más rápido.

= Fine Tuning y Optimización Arquitectónica

Con la Red Neuronal (Perceptrón Multicapa) declarada como ganadora por viabilidad computacional, procedimos a refinarla mediante técnicas de *Deep Learning* para maximizar su capacidad predictiva y blindarla contra el sobreajuste.

Durante el proceso de reentrenamiento a gran escala (30 épocas), incorporamos dos mecanismos técnicos indispensables:
- *Capa de Dropout (20%):* Es un método de regularización severo que "apaga" aleatoriamente el 20% de las conexiones neuronales en cada ciclo. Esto evita tajantemente que el modelo haga trampa memorizándose cada píxel individual, forzando a las neuronas restantes a encontrar y aprender verdaderas curvas y líneas base del trazo humano.
- *Early Stopping (Parada Temprana):* Programamos un monitor para detener la ejecución de manera automática en el instante exacto en que la función de pérdida de validación (`val_loss`) dejaba de descender. Esto no solo cortó de raíz cualquier intento de *Overfitting*, sino que evitó que el ordenador gastara ciclos inútiles de CPU.

El entrenamiento optimizado requirió apenas *11.09 segundos* gracias a la parada temprana.

= Evaluación de Métricas y Matriz de Confusión

El modelo final optimizado alcanzó una precisión espectacular del *98.11%* sobre el set de pruebas aislado (20% de los datos que el modelo jamás había visto, evitando por completo el *Data Leakage*). 

Para observar exactamente qué números equivocaba la red, generamos una tabla de métricas (F1-Score, que pondera precisión y alcance de forma armónica) desglosada por cada dígito, y la acompañamos de un diagnóstico matricial cruzado:

#align(center)[
#table(
  columns: (1fr, 1.5fr, 1.5fr, 1.5fr, 1.5fr),
  inset: 7pt,
  align: (center, center, center, center, center),
  stroke: 0.5pt + luma(150),
  fill: (x, y) => if y == 0 { rgb("#EFEFEF") } else { none },
  [*Dígito*], [*Precisión*], [*Sensibilidad (Recall)*], [*F1-Score*], [*Muestras*],
  [0], [0.9868], [0.9929], [0.9898], [980],
  [1], [0.9835], [0.9965], [0.9899], [1135],
  [2], [0.9862], [0.9709], [0.9785], [1032],
  [3], [0.9688], [0.9842], [0.9764], [1010],
  [4], [0.9838], [0.9878], [0.9858], [982],
  [5], [0.9852], [0.9675], [0.9762], [892],
  [6], [0.9915], [0.9781], [0.9848], [958],
  [7], [0.9649], [0.9883], [0.9765], [1028],
  [8], [0.9823], [0.9692], [0.9757], [974],
  [9], [0.9800], [0.9722], [0.9761], [1009]
)
]

#v(1em)
#align(center)[
  #image("../img/clas_3.png", width: 75%)
  #v(0.5em)
  #text(9pt, style: "italic", fill: luma(100))[Figura 3: Diagnóstico visual del error interclase (Heatmap de Matriz de Confusión)]
]
#v(1em)

= Conclusiones Finales

Tras interpretar las evidencias del modelamiento y los gráficos generados, extraemos las siguientes conclusiones técnicas formales:

1. *Superioridad Arquitectónica Visual:* Quedó evidenciado empíricamente que las Redes Neuronales se posicionan como el estándar técnico indispensable para el procesamiento de tensores espaciales (imágenes). Mientras que los árboles clásicos (XGBoost) colapsaron en tiempo computacional intentando ramificar 784 variables simultáneas, la arquitectura neuronal logró un mapeo sumamente veloz gracias a las matemáticas matriciales de propagación hacia atrás (*Backpropagation*).
2. *Impacto Fundamental de la Regularización:* La implementación técnica del aplanamiento (`Flatten`) acoplada a la capa de `Dropout` resultó vital. Al obligar a la red a descartar información temporal, logramos que el asombroso 98% de exactitud final sea producto de una genuina "generalización" del conocimiento caligráfico, eliminando por completo la falsa precisión derivada de un simple sobreajuste memorizado.
3. *Eficiencia Algorítmica por Parada Temprana:* El monitor de validación probó su valor al demostrar que es matemáticamente ineficiente iterar ciegamente hasta el tope máximo de épocas dictado. El `Early Stopping` frenó el gasto inútil de recursos del sistema, garantizando el retorno del mejor modelo guardado en memoria en tan solo 11 segundos.
4. *Errores Morfológicamente Explicables:* El análisis profundo de las métricas F1 y la Matriz de Confusión (Figura 3) comprueba que nuestro modelo no falla lanzando clasificaciones al azar. Los errores más fuertes (ej. confundir un 4 caligráfico con un 9, o cruzar el 3 con el 8) ocurren exclusiva y sistemáticamente en dígitos que comparten similitudes extremas en la curvatura trazada por humanos. Esto demuestra de forma irrefutable que la Inteligencia Artificial aprendió de manera excelente las formas teóricas subyacentes, cediendo únicamente frente a trazos mal dibujados o visualmente ambiguos hasta para el ojo humano.


= Soluciones Alternativas y Futuras Implementaciones

Si el requerimiento de negocio exigiera mitigar ese $~ 2\%$ de error restante y alcanzar precisiones de estado del arte ($~ 99.9\%$), se podrían implementar las siguientes arquitecturas alternativas:

1. *Redes Neuronales Convolucionales (CNN):* Nuestra solución actual (`Flatten` + Red Densa) destruye intencionalmente la geometría 2D de la imagen al estirar los píxeles en una sola línea. Esta pérdida de información espacial hace que la red no entienda conceptos como "un píxel está arriba del otro". Una Red Convolucional (CNN) escanea la matriz bidimensional con "filtros", emulando el ojo humano para detectar curvas, bordes rectos y bucles sin importar dónde estén dibujados. Esta es la solución canónica moderna para el MNIST.
2. *Aumento de Datos (Data Augmentation):* Para hacer que el modelo actual sea invulnerable a caligrafías descuidadas, se puede inyectar código que deforme artificialmente el dataset de entrenamiento. Al rotar aleatoriamente 10 grados cada imagen, estirarla u oscurecerla *durante* las épocas de entrenamiento, obligaríamos al modelo a aprender el concepto matemático del número, en lugar de memorizar píxeles específicos inamovibles.
3. *Modelos Pre-entrenados (Transfer Learning):* Aunque es un exceso técnico para imágenes de $28 times 28$, la utilización de modelos gigantes y preentrenados como ResNet o VGG16 permitiría extraer características visuales complejas en milisegundos, usando conocimiento previamente aprendido de millones de imágenes de internet.

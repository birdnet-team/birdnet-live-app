# Ajustes

BirdNET Live reutiliza una misma pantalla de Ajustes en varios flujos de trabajo. El botón :app-tuneRounded: abre las secciones relevantes para la pantalla desde la que llegas.

El botón :app-helpOutline: junto a un ajuste abre una breve explicación. Los asistentes de configuración de Point Count, Survey, ARU y Análisis de archivos usan el mismo botón y los mismos iconos para los controles que comparten con los Ajustes o entre sí.

## Cómo funciona el alcance de los ajustes

- Abrir Ajustes desde Inicio muestra la pantalla completa.
- Abrir Ajustes desde Live, Survey, Point Count o Análisis de archivos filtra la pantalla a las secciones relevantes.

## Cómo encontrar un ajuste

Los ajustes están agrupados en secciones como **General**, **Inferencia** y **Privacidad**. La pantalla se abre con todas las secciones contraídas, así que empieza como una lista corta de nombres de sección, cada uno con una breve descripción. Toca el encabezado de una sección para expandirla y vuelve a tocarlo para contraerla; puede haber varias secciones abiertas a la vez. Mientras te desplazas por una sección abierta, su título permanece en la parte superior de la pantalla, así que puedes contraer una sección larga sin tener que volver arriba.

Para encontrar un ajuste por su nombre, toca el botón :app-searchRounded: de la barra superior y escribe parte del nombre. Los resultados muestran cada ajuste coincidente junto con su sección; al tocar uno se abre esa sección y la pantalla se desplaza hasta el ajuste. Un ajuste que solo aparece cuando otro interruptor está activado (como la voz de los anuncios mientras los anuncios están desactivados) se muestra en los resultados una vez que ese interruptor está activado. Los ajustes cuyo propio nombre coincide aparecen primero; al escribir el nombre de una sección también se muestran todos sus ajustes. Las opciones que están dentro de una subpágina o una superposición, como los formatos de exportación individuales o las casillas de Ignorar especies, se encuentran a través de su entrada (**Formatos**, **Contenido**, **Ignorar especies**).

## General

### Idioma de la aplicación

Establece el idioma de la interfaz.

### Nombres de especies

Controla el idioma usado para los nombres de especies. **Sistema** usa el idioma preferido del teléfono cuando ese nombre está disponible, incluso si la interfaz recurre al inglés. **Igual que la app** usa en su lugar el idioma de la interfaz.

### Mostrar nombres científicos

Muestra los nombres científicos bajo los nombres comunes en toda la aplicación.

### Mostrar todas las especies detectadas

Solo en Live Mode y Point Count. Desactivado de forma predeterminada, por lo que estas pantallas siguen mostrando únicamente las especies detectadas en el último ciclo de inferencia: en la práctica, las que están vocalizando ahora mismo. Actívalo para que cada especie detectada durante la Session en curso permanezca visible en la lista, incluso después de dejar de vocalizar o de caer por debajo del umbral de confianza.

Cuando está activado, aparece **Orden de la lista de especies**. **Más recientes primero** muestra arriba las especies que están vocalizando, ordenadas por su confianza actual, y después las especies retenidas por su detección más reciente. **Confianza** ordena por la confianza más alta alcanzada por cada especie durante la Session, **Alfabéticamente** por el nombre común localizado y **Ocurrencias** por el número de detecciones. En cualquier modo de orden, el porcentaje y la barra de confianza solo aparecen mientras esa especie está vocalizando (las filas retenidas de especies que han callado se atenúan), y las detecciones repetidas muestran un contador al final de la fila del nombre común. Cuando una especie deja de vocalizar, un segundo indicador detrás de él muestra la mayor confianza que alcanzó durante la Session, en el color de confianza.

### Nombre del observador

La configuración de Survey, Point Count y ARU recuerda el último nombre de observador no vacío introducido en cualquiera de esos modos y lo rellena la próxima vez que prepares una Session de campo. Así el uso repetido en un teléfono de campo personal sigue siendo rápido, y aun así puedes editar o borrar el observador antes de iniciar una Session.

### ID de ARU/estación

La configuración de ARU recuerda el último ID de ARU/estación no vacío y lo rellena para el siguiente despliegue. Cuando está presente, el ID se incluye en el nombre de la Session ARU y en los nombres de archivo de exportación, de modo que los despliegues repetidos en puntos fijos siguen siendo identificables fuera de la aplicación.

### Visualización de marcas de tiempo

Controla cómo aparecen las horas de cada detección en la revisión de la Session.

- **Relativa** muestra el desplazamiento desde el inicio de la grabación, por ejemplo `00:12:34`. Ideal para revisar una sola Session y seguir el cabezal de reproducción del espectrograma.
- **Absoluta** muestra la hora local en que se capturó la detección, por ejemplo `08:42:17`. Ideal para cotejar con notas de campo, registros meteorológicos o grabaciones simultáneas.

Si una detección cae en un día natural distinto al del inicio de la Session (por ejemplo, en un muestreo nocturno), la hora absoluta recibe el sufijo `+1d`, para que nadie confunda el coro del amanecer de mañana con el de hoy.

Cuando se selecciona **Absoluta**, aparece un interruptor adicional: **Mostrar segundos en marcas de tiempo**. Desactívalo si prefieres el más compacto `08:42` frente a `08:42:17`; resulta útil al recorrer listas largas de detecciones. Los desplazamientos relativos siempre muestran segundos, porque al revisar hace falta precisión inferior al minuto para alinearse con el cabezal de reproducción del espectrograma.

El almacenamiento y las exportaciones usan siempre instantes en UTC, independientemente de este ajuste, así que la elección nunca afecta a los datos, solo a cómo se muestran.

## Apariencia

### Tema

Elige **Oscuro**, **Claro** o **Sistema**.

Si **Color dinámico** está activado, BirdNET Live también intenta adoptar la paleta del sistema de tu dispositivo Android. Esto solo tiene efecto en dispositivos Android compatibles; en iPhone y iPad la aplicación sigue usando el tema estándar de BirdNET Live, así que activar el interruptor allí no cambia nada.

Activa **Tema de alto contraste** para usar una paleta de interfaz en blanco y negro, clara u oscura, con texto más grueso y superficies con borde en lugar de tarjetas tintadas. Sigue la elección **Oscuro**, **Claro** o **Sistema**, tiene prioridad sobre el color dinámico mientras está activo y conserva los colores de peligro, advertencia, validación, modo, puntuación y espectrograma.

## Audio y grabación

Estos controles aparecen en los flujos de trabajo en directo basados en audio.

### Fuente de audio

Un panel con dos controles independientes: **Micrófono** —desde qué entrada grabar— y **Procesamiento** —cuánto puede alterar el teléfono la señal de entrada—. Se combinan libremente, así que un micrófono USB grabado *sin procesar* es una configuración perfectamente válida. Tu selección se mantiene entre reinicios de la aplicación, y el mismo selector aparece en las pantallas de configuración de Survey, Point Count y ARU. Los cambios surten efecto de inmediato: incluso a mitad de grabación, la aplicación cambia el micrófono bajo la Session en curso en lugar de esperar a la siguiente.

**Micrófono** enumera por nombre cada entrada que expone el teléfono: micrófonos USB, con cable y Bluetooth y, en muchos teléfonos, también los micrófonos integrados por separado (por ejemplo, *inferior* y *trasero*). Los kits de micrófono inalámbrico como el Rode Wireless GO o el DJI Mic se conectan mediante un receptor USB-C, así que aparecen aquí como dispositivos de audio USB normales y con calidad completa.

**Procesamiento** es la parte que más importa, y es **solo para Android**. Los teléfonos aplican por defecto al audio del micrófono un DSP ajustado a la voz —reducción de ruido, modelado espectral y ganancia automática— porque el micrófono se usa sobre todo para llamadas. Ese procesamiento trata el canto de las aves como ruido que hay que suprimir, y ningún ajuste corriente lo desactiva. La única salida es pedirle a Android una *fuente de audio* distinta:

| Opción | Qué hace |
|---|---|
| **Predet. del teléfono** | Lo que tu teléfono hace normalmente, procesamiento de voz incluido. El comportamiento original y todavía el predeterminado, para que nada cambie para los usuarios existentes. |
| **Sin procesar** | La señal cruda del micrófono: sin reducción de ruido ni ganancia automática. Suele ser la mejor opción para aves. |
| **Reconocimiento de voz** | También desactiva la reducción de ruido y la ganancia automática, y funciona en casi cualquier teléfono. |

**Pruébalas y compara.** Cuál gana depende realmente del terminal. *Sin procesar* es lo ideal, pero Android solo lo respeta en teléfonos cuyo fabricante declara compatibilidad; en el resto recurre silenciosamente al comportamiento por defecto y suena igual que *Predet. del teléfono*. Para eso está *Reconocimiento de voz*: las reglas de compatibilidad de Android **exigen** que con él la ganancia automática y la supresión de ruido estén desactivadas, así que entrega audio sin procesar de forma fiable incluso en teléfonos que ignoran *Sin procesar*. Si cambiar a *Sin procesar* no cambia nada, cambia a *Reconocimiento de voz*.

Espera que las opciones sin procesar suenen **más bajas**: es la ausencia de ganancia automática, no un fallo. Sube la **Ganancia** para compensarlo si el medidor de nivel se ve bajo.

**En iOS** el control de Procesamiento está oculto y el panel es simplemente una lista de micrófonos. iOS ya entrega a la aplicación audio esencialmente sin procesar, así que no hay nada equivalente que elegir.

### Ganancia

Amplificador lineal aplicado al audio entrante antes de que llegue al espectrograma y al clasificador. Déjalo en **1,0×** salvo que tu entrada sea sistemáticamente demasiado baja: por ejemplo, un micrófono de solapa de alta impedancia conectado a un teléfono, o una interfaz USB con el preamplificador demasiado bajo. Subir la ganancia por encima de 1,0 no hará aparecer por arte de magia vocalizaciones que el micrófono nunca captó; solo reescala lo que el micrófono entregó, así que los sonidos fuertes cercanos pueden saturar. Por debajo de 1,0 resulta útil en el caso poco frecuente de que una entrada demasiado fuerte sature el espectrograma.

### Filtro de paso alto (Hz)

Recorta el contenido de baja frecuencia antes de la inferencia mediante un filtro Butterworth de 24 dB/octava; el valor del control deslizante es la frecuencia de corte de −3 dB. **0 Hz lo desactiva.** Un corte de 100–200 Hz elimina viento, retumbe del tráfico y ruido de manipulación sin afectar a la mayoría de las especies; al acercarse a 500–1000 Hz empiezan a desaparecer las vocalizaciones graves, los búhos, las aves galliformes y el bramido del avetoro, así que sube tanto solo si estás ignorando deliberadamente esas especies a cambio de un espectrograma mucho más limpio en un entorno urbano ruidoso. El corte que elijas debería verse como una línea horizontal nítida en el espectrograma en directo.

### Modo de grabación

Este ajuste controla Live Mode. Point Count tiene su propia opción de grabación en el paso de ajustes de análisis; los nuevos conteos usan **Completa** de forma predeterminada. Survey también tiene una opción independiente en su configuración.

- **Completo** — guardar toda la grabación
- **Solo detecciones** — guardar fragmentos alrededor de las detecciones
- **Desactivado** — sin grabación de audio

### Contexto del clip

Cuando **Solo detecciones** está activo, la aplicación muestra un único control **Contexto del clip** (0–5 s) que fija cuánto audio se conserva a **ambos lados** de cada detección. Point Count usa este mismo valor al seleccionar **Solo clips** en su configuración y permite cambiarlo allí. Cada fragmento dura `ventana de análisis + 2 × contexto del fragmento`, así que con una ventana de análisis de 3 s y el contexto predeterminado de 1 s el fragmento guardado es de 5 s. Con un contexto de 2 s se obtiene un fragmento de 7 s (2 s previos + 3 s de audio analizado + 2 s posteriores). Los valores mayores te dan más margen para la inspección visual o para herramientas de revisión externas a costa de espacio en disco; 0 guarda solo la ventana analizada.

### Formato de grabación

Elige **WAV** o **FLAC**. WAV ocupa más, pero es ampliamente compatible y rápido de inspeccionar. FLAC mantiene la misma calidad de audio sin pérdidas usando menos almacenamiento, lo que suele ser mejor para Sessions largas.

Este ajuste se aplica al audio grabado por BirdNET Live. **Análisis de archivos** conserva una copia gestionada por la aplicación del archivo importado en su formato original, de modo que los archivos MP3, AAC, WAV y FLAC siguen siendo revisables sin un paso de conversión adicional.

### Guardar Sessions automáticamente (Live y Point Count)

Al activarlo (el valor predeterminado), una Session de Live o Point Count completada se añade a tu biblioteca automáticamente en el momento en que termina. Al desactivarlo, una Session finalizada se abre en la revisión marcada como **sin guardar**: el icono de guardar aparece resaltado y debes tocarlo para conservar la Session. Salir de la revisión sin guardar descarta la Session y sus grabaciones. Esto encaja con escuchas rápidas en las que solo quieres conservar algún resultado destacable en lugar de acumular cada grabación corta. Survey y los despliegues ARU siempre se guardan automáticamente —una ejecución larga sin supervisión es demasiado valiosa como para perderla por olvidar tocar Guardar—, así que este interruptor no se aplica allí.

Independientemente de este ajuste, Live Mode y Point Count guardan una Session parcial al inicio, cada 30 segundos y cuando la aplicación deja el primer plano, y escriben la Session terminada en el disco antes de liberar el micrófono. Así se limita la pérdida de datos tras un cierre inesperado, un corte de energía o si el sistema cierra la aplicación mientras estaba en segundo plano: esa Session aparece en la biblioteca, marcada como interrumpida si la aplicación terminó a mitad de la Session, y puedes borrarla allí si no querías conservarla. Con el guardado automático desactivado, una Session terminada a la que llegas en la revisión sigue abriéndose como sin guardar y se descarta si sales sin guardar. Survey y ARU guardan sus puntos de control independientemente de este ajuste.

### Iniciar grabación automáticamente (solo Live Mode)

Al activarlo, Live Mode empieza a grabar en cuanto se abre la pantalla y el modelo termina de cargarse, sin tener que tocar el botón del micrófono. Útil para instalaciones tipo quiosco, uso con las manos libres (por ejemplo, el dispositivo montado en el campo) o cualquier flujo en el que abrir Live ya signifique «empezar ahora». Desactivado de forma predeterminada para que un toque accidental en la tarjeta Live de la pantalla de inicio no comience una Session en silencio. El inicio automático se produce solo una vez por visita a la pantalla, así que detener una Session y volver a tocar el micrófono sigue funcionando como reinicio manual.

Este ajuste rige la apertura de Live Mode desde dentro de la aplicación. [Escucha rápida](live-mode.md) — el widget de Android o, en iOS, el atajo, la frase de Siri y la acción del icono — empieza a escuchar al activarse, sea cual sea este ajuste, y no lo modifica. Si ya hay una Session de Point Count, Survey, Análisis de archivos o modo ARU en marcha o iniciándose, se conserva esa Session y se te pide que la detengas primero.

### Continuar con la pantalla apagada

**Live Mode** pausa la captura y la identificación al bloquear la pantalla o salir de la aplicación y reanuda la misma Session al volver. Continuar en segundo plano está desactivado de forma predeterminada. Tras la primera vuelta, un diálogo explica cómo activarlo; también puedes usar el interruptor de los ajustes de Live Mode. Elige un **Tiempo máximo en segundo plano** de 15, 30, 60 o 120 minutos (30 de forma predeterminada). El temporizador empieza al salir, se cancela si vuelves antes del límite y vuelve a empezar en cada salida. Al agotarse, termina la Session y abre la revisión con el motivo. El guardado automático sigue determinando si se conserva inmediatamente o aparece sin guardar.

**Point Count** continúa de forma predeterminada al bloquear la pantalla o cambiar de aplicación con la pantalla encendida y termina tras la duración elegida. Su interruptor **Continuar con la pantalla apagada** solo aparece en el primer paso de configuración. Desactívalo para terminar antes al realizar esas acciones. El signo de interrogación explica el comportamiento. Pausar y reanudar dejaría un hueco en el protocolo cronometrado. La pantalla de listo resume la elección y la revisión de la Session muestra el motivo de un final anticipado.

Android muestra una notificación persistente con Abrir y Detener durante el funcionamiento en segundo plano. Durante un Point Count la pantalla puede apagarse normalmente; Live Mode la mantiene encendida hasta que bloqueas el teléfono o sales de la aplicación. Si no puede iniciarse, mantén la aplicación abierta: en segundo plano Live Mode se pausa y Point Count termina. Salir durante el inicio de un Point Count lo cancela con un mensaje; configúralo de nuevo. En Windows, minimizar nunca pausa Live Mode ni termina Point Count, independientemente de estos interruptores.

## Inferencia

### Duración de la ventana

Controla la longitud de la ventana de análisis. Los valores disponibles son **1**, **3**, **5**, **7**, **10** y **15** segundos.

### Umbral de confianza

Determina cómo de conservadoras deben ser las detecciones. El valor predeterminado es **35 %**, que mantiene la lista en directo centrada en coincidencias más sólidas y deja margen para vocalizaciones lejanas o parcialmente enmascaradas. Bájalo si estás muestreando especies raras o discretas y piensas revisar más candidatos después; súbelo cuando el ruido de fondo o los falsos positivos frecuentes saturen la Session.

### Sensibilidad

Un desplazamiento en el eje x aplicado a las puntuaciones de probabilidad brutas del modelo antes de la agrupación de puntuaciones, el filtrado geográfico y el umbral de confianza. El modelo de audio de BirdNET ya incluye una activación sigmoide, así que BirdNET Live primero convierte cada probabilidad de vuelta al espacio de logits, suma el sesgo de sensibilidad y luego la convierte de nuevo en probabilidad. Los valores más altos hacen el detector más permisivo: vocalizaciones más débiles o ambiguas superan el umbral, a costa de más falsos positivos. Los valores más bajos son más estrictos y solo dejan pasar detecciones seguras. El valor predeterminado de **1,0** no aplica desplazamiento y coincide con la referencia de BirdNET. Prueba **1,25** si sospechas que el modelo se pierde vocalizaciones lejanas; baja a **0,75** si te inundan detecciones de baja calidad de especies comunes. La sensibilidad se aplica en caliente: cambiarla a mitad de Session surte efecto en la siguiente ventana de inferencia.

### Tasa de inferencia

Controla con qué frecuencia BirdNET ejecuta la inferencia. El control
deslizante usa los mismos pasos de **0,10–1,00 Hz** que la configuración de
Survey y ARU. Las ventanas se anclan a las muestras de audio capturadas y no
a la finalización de un temporizador, de modo que guardar un fragmento o una
llamada al modelo temporalmente lenta no desplaza las ventanas posteriores.
Con los mismos ajustes de inferencia, Live Mode, Point Count y Survey
analizan las mismas ventanas y registran las mismas detecciones. Las
frecuencias más bajas reducen el trabajo del modelo y el consumo de batería,
pero dejan huecos más amplios entre ventanas, por lo que es más fácil perder
vocalizaciones muy breves. Los nuevos ajustes de Survey usan **0,70 Hz** de
forma predeterminada como término medio; **0,30 Hz** sigue siendo la opción
explícita de máxima autonomía. El análisis de archivos no tiene frecuencia de
inferencia: usa un ajuste de [solapamiento](file-analysis.md) en su lugar.

Si un dispositivo no puede seguir la frecuencia elegida (la inferencia se
queda un paso completo por detrás de la captura durante varias ventanas
seguidas), la Session reduce la frecuencia en 0,30 Hz, y lo repite mientras el
dispositivo siga quedándose atrás, hasta un mínimo de 0,10 Hz. La frecuencia
reducida pasa a ser el ajuste de todos los modos: Live, Point Count, Survey y
ARU, y por tanto de sus asistentes de configuración, de modo que la siguiente
Session en cualquier modo empiece con una frecuencia que este dispositivo
pueda mantener. Los ajustes y los asistentes muestran bajo el control
deslizante una nota que indica que el dispositivo es demasiado lento por
encima de esa frecuencia. La nota no es permanente: cada Session mide cuánto
tarda su inferencia y, cuando hay margen suficiente, el límite sube, y con él
las frecuencias que había reducido, como máximo hasta su valor anterior.
Cuando el dispositivo mantiene 1,00 Hz, la nota desaparece. Una frecuencia que
hayas ajustado tú nunca se aumenta, y los controles se pueden seguir ajustando
libremente. Sin esto, un dispositivo lento acumula un retraso que acaba
sobrescribiendo el audio del que se recortan los fragmentos de detección, y
las detecciones se quedan sin audio.

### Ignorar especies

Abre un panel con filtros binarios de inferencia. Marca **Aves**, **Mamíferos**, **Anfibios** o **Insectos** para suprimir toda esa clase taxonómica. Las cuatro casillas están desactivadas de forma predeterminada.

**Ignorar especies comunes por encima de** va de **80–100 %** y suprime especies cuyo resultado actual del geomodelo supera estrictamente el límite elegido. El valor predeterminado **100 %** no ignora especies por su abundancia; bajarlo ignora más especies comunes. El panel ejecuta el geomodelo una vez para la ubicación actual y muestra el total de especies ignoradas. Los cambios reutilizan esa predicción almacenada sin repetir la inferencia. La regla de abundancia necesita ubicación; el filtro de grupos taxonómicos funciona sin ella.

El filtro pone exactamente a cero las probabilidades ignoradas del geomodelo y del modelo de audio inmediatamente después de la activación sigmoide y antes de la agrupación temporal. No pueden contribuir a resultados posteriores ni convertirse en detecciones mostradas, guardadas, anunciadas o exportadas. Los cambios durante una Session activa de Live Mode, Point Count, Survey o ARU se aplican a la siguiente ventana; el análisis de archivos usa los valores elegidos al iniciar.

### Sonidos no animales

Desactivado de forma predeterminada. Además de fauna, el modelo reconoce 16 clases de sonidos no animales: aeronave, bote, motosierra, motor, explosión, fuego, fuegos artificiales, arma de fuego, martillo, vehículo de motor, música, herramienta eléctrica, sierra, sirena, tren y bocina. Activa el interruptor para que se registren como cualquier otra detección en todos los modos, con una imagen, una descripción y un nombre en el idioma de los nombres de especies.

Una sirena no tiene área de distribución, así que los filtros geográficos nunca eliminan las clases de sonido y Explorar no las muestra. Tampoco se incluyen en el recuento de **Ignorar especies**. Un cambio se aplica a la siguiente ventana de inferencia de una Session en curso de Live Mode, Point Count, Survey o ARU; el análisis de archivos usa el valor elegido al iniciar el análisis. Las clases de sonido registradas aparecen entre las detecciones de la Session y se incluyen en su recuento de especies.

El interruptor está desactivado de forma predeterminada porque BirdNET Live es un identificador de fauna y un coche que pasa no tiene cabida en la mayoría de las listas de especies. Actívalo cuando te interesen los sonidos en sí, por ejemplo para documentar motosierras, disparos o tráfico en un punto de seguimiento.

BirdNET Live suaviza internamente las puntuaciones a lo largo de las ventanas
de inferencia recientes para reducir falsos positivos puntuales. Esta
agrupación no se expone como ajuste de usuario; de forma predeterminada usa
agrupación adaptativa Log-Mean-Exp con cinco ventanas recientes y un límite de
antigüedad de 10 segundos en tiempo real. Las detecciones aceptadas muestran la
mayor confianza reciente respaldada por el modelo, de modo que las
vocalizaciones evidentes pueden seguir mostrando confianza alta en lugar de
quedar aplanadas por el suavizado. Todos los modos convierten ahora ese
resultado de agrupación en detecciones de la misma manera: una detección
comienza en su ventana de apoyo más temprana, lleva la puntuación respaldada
más alta y termina al final de la última ventana de apoyo.

## Espectrograma

### Tamaño del espectrograma

Define cuánto espacio de la pantalla ocupa el espectrograma en vivo en Live Mode, Point Count, Survey y ARU. **Completo** es la altura habitual. **Medio** y **Pequeño** la reducen al 75 % y al 50 % y ceden la diferencia a la lista de detecciones, la opción adecuada cuando en el teléfono en vertical miras sobre todo la lista. **Desactivado** quita el espectrograma por completo; en Survey y ARU desaparece también la pestaña del espectrograma. En horizontal, **Medio** y **Pequeño** acortan el espectrograma en su mitad de la pantalla (el espacio debajo queda vacío por ahora), y **Desactivado** deja toda la pantalla a la lista de detecciones. Los espectrogramas de las Sessions guardadas y de la reproducción no se ven afectados.

### Tamaño FFT

Controla la resolución en frecuencia del espectrograma.

### Paleta de colores

Elige **Viridis**, **Magma**, **Plasma**, **Cividis**, **Jet**, **Turbo**, **Escala de grises** o **BirdNET**. **Turbo** es la opción arcoíris moderna, similar a Jet.

### Duración (velocidad de desplazamiento)

Controla cuánto tiempo se ve en la ventana del espectrograma.

### Rango de frecuencias

Establece la frecuencia superior mostrada.

### Amplitud logarítmica

Aplica escalado logarítmico al espectrograma para leerlo con más facilidad.

### Calidad del espectrograma

Controla con qué suavidad se escala la imagen del espectrograma. **Media** es el equilibrio predeterminado. Elige **Baja** en teléfonos antiguos cuando el desplazamiento se entrecorta o el dispositivo se calienta; elige **Alta** cuando prefieras una imagen más suave y tu dispositivo tenga margen de GPU. La intuición: esto solo cambia el coste de renderizado, no el análisis de audio ni los resultados de detección.

## Reproducción y anuncios

Cuando abres Ajustes desde Análisis de archivos, esta sección se llama **Reproducción** y solo contiene los ajustes de reproducción.

### Reproductor superpuesto en la revisión

Al activarlo (el valor predeterminado), escuchar un fragmento de audio en la revisión de una Session compuesta solo por fragmentos (donde no hay grabación completa ni espectrograma disponibles) abre un reproductor modal superpuesto, con controles de reproducción y vista previa del espectrograma, en lugar de reproducir el fragmento en segundo plano. Si una Session tiene audio completo, este ajuste se omite y el reproductor superpuesto nunca se muestra.

### Reproducir notas de voz automáticamente

Desactivado de forma predeterminada. Al activarlo, una nota de voz adjunta a una anotación con marca de tiempo se reproduce automáticamente durante la revisión de la Session en el momento en que el cabezal de reproducción cruza su posición registrada. La nota se mezcla sobre la grabación en lugar de pausarla, así que oyes tu comentario en contexto junto al audio original. Déjalo desactivado si prefieres lanzar las notas manualmente tocando su etiqueta de anotación.

### Atenuación durante notas de voz

Solo se muestra cuando **Reproducir notas de voz automáticamente** está activado. Controla cuánto se baja la grabación principal mientras suena una nota de voz automática. Los valores más altos hacen las notas habladas más fáciles de oír; los más bajos dejan oír más de la grabación original por debajo de la nota.

### Anuncios

Estos ajustes controlan si BirdNET Live **lee las detecciones en voz alta por los auriculares o el altavoz del teléfono** mientras una Session está grabando. Toda la función está **desactivada de forma predeterminada** porque cambia el entorno acústico alrededor del micrófono: activarla es una decisión consciente. No hay asistente de configuración: los selectores de nivel de detalle × frecuencia que aparecen abajo *son* toda la configuración, así que puedes tocar otro preajuste en cualquier momento y oír la diferencia al instante. La intuición: en muestreos largos no puedes estar mirando la pantalla; una voz discreta al oído te permite mantener la vista en el hábitat y aun así saber qué se acaba de oír.

### Anunciar detecciones en voz alta

Desactivado de forma predeterminada. Al activarlo, la aplicación pronuncia cada detección aceptada mediante la síntesis de voz integrada de tu dispositivo. **Se recomiendan encarecidamente los auriculares**: usar el altavoz del teléfono arriesga a que el anuncio sea captado por el micrófono y detectado de nuevo, por lo que la aplicación silencia brevemente la grabación alrededor de cada locución para evitar ese bucle (consulta *Silenciar micrófono al hablar* más abajo).

### Nivel de detalle

Cuánto dice la aplicación sobre cada detección. **Mínimo** pronuncia solo el nombre de la especie (lo mejor para muestreos muy largos en los que solo quieres la señal). **Equilibrado** es el valor predeterminado: frases breves y variadas como *«Petirrojo»*, *«Se oye un petirrojo»*, *«Otra vez petirrojo»*. **Hablador** añade algo más de contexto y se acerca a tener a alguien comentando a tu lado. **Personalizado** aparece automáticamente si ajustas a mano los valores numéricos de Avanzado. La intuición: los mismos ajustes de limitación pueden resultar demasiado silenciosos o demasiado parlanchines según cómo estén redactados; el nivel de detalle te permite mantener el ritmo y regular solo la cantidad de palabras.

### Frecuencia

Con qué frecuencia se permite que la aplicación hable. Cinco pasos, del más silencioso al más hablador. **Mínima** y **Escasa** esperan mucho entre anuncios y limitan el ritmo: van bien para muestreos de varias horas en los que quieres percibir la actividad sin un comentario continuo. **Normal** es la cadencia conversacional predeterminada. **Frecuente** acorta los intervalos y sube el tope; adecuado para Sessions cortas de Live o cuando quieres una respuesta más cercana al tiempo real. **Constante** elimina por completo el retraso inicial y deja que la aplicación hable en casi cada ciclo de detección: útil para demostraciones, accesibilidad, o cuando el hueco antes del primer anuncio con *Frecuente* se te hace largo. **Personalizado** aparece cuando cambias los campos de temporización en Avanzado. La intuición: este es el único mando que decide si la aplicación se queda en segundo plano o pasa a ser una presencia; toca otro preajuste y oirás la nueva cadencia en el siguiente ciclo de detección, sin botón de guardar.

### Voz

Toca la fila de voz para elegir entre las voces de síntesis instaladas para el idioma de los anuncios, o deja seleccionada **Voz predeterminada** para que decida el dispositivo. La disponibilidad y la calidad de las voces dependen del sistema operativo y de los paquetes de voz instalados; puedes instalar voces adicionales desde los ajustes de síntesis de voz del dispositivo.

**Velocidad** abarca de 0,5× a 1,5×; el valor predeterminado 1,0× es el ritmo «normal» de la plataforma. **Tono** abarca de 0,7× a 1,3×. Bajar un poco el tono y ralentizar ligeramente puede facilitar entender los anuncios al aire libre con viento o agua corriendo de fondo. *Escuchar un ejemplo* permite escuchar la voz seleccionada, el estilo actual de redacción, la velocidad y el tono sin salir de Ajustes. Los cambios se aplican al siguiente anuncio.

### Avanzado

Una sección desplegable que expone unos cuantos interruptores de enrutado de audio más el selector de modo de activación. Por lo general no necesitas abrirla: los preajustes de nivel de detalle y frecuencia de arriba son los únicos mandos que importan en el día a día. Los valores numéricos de limitación (margen inicial, intervalo mínimo, máximo por minuto, silencio en rachas, restablecimiento de recencia) están agrupados en el control **Frecuencia**, de modo que hay un único lugar evidente para subir o bajar la cadencia.

- **Permitir altavoz del teléfono** — Cuando está desactivado, los anuncios se omiten en silencio si no hay auriculares ni altavoz externo conectados. Cuando está activado, se usa el altavoz del teléfono como alternativa. Actívalo para escuchar de forma informal en casa; déjalo desactivado en el trabajo de campo para garantizar que no haya acople acústico con el micrófono.
- **Silenciar micrófono al hablar** — Sustituye el audio entrante por silencio mientras la aplicación habla, de modo que la salida del altavoz no pueda ser captada por el micrófono y detectada de nuevo. Muy recomendable (y el valor predeterminado). Desactívalo solo si tu micrófono está aislado acústicamente del altavoz del teléfono, por ejemplo un micrófono de solapa en otro cable o unos auriculares Bluetooth.
- **Atenuar otro audio** — Reduce brevemente el volumen de la música o los pódcast de otras aplicaciones durante el anuncio y lo restaura después. Activado de forma predeterminada. Si está desactivado, el anuncio suena a la vez sin bajar el resto.
- **Tono previo al anuncio** — Reproduce un tono breve y suave antes de cada locución para que tu oído tenga un momento para pasar de la escucha pasiva a atender a la voz. Activado de forma predeterminada. Especialmente útil cuando los anuncios son poco frecuentes o cuando tienes música de fondo.
- **Qué anunciar** — Elige qué detecciones son siquiera candidatas a un anuncio. *Cada detección* (predeterminado) deja que decida la limitación. *Primera vez por Session* anuncia una especie solo la primera vez que aparece en la Session actual. *Solo lista de seguimiento* limita los anuncios a las especies de tu lista de seguimiento (útil en trabajos de muestreo dirigidos, en los que quieres oír solo tus taxones prioritarios y nada más).

## Ubicación y filtro de especies

### Usar GPS

Usa el GPS del dispositivo en lugar de coordenadas manuales. En Android, las
posiciones proceden del proveedor de ubicación de la plataforma y no de los
servicios de Google Play, así que la aplicación no dispara el diálogo de
precisión de ubicación de Google. Con esto desactivado, la aplicación nunca lee
el GPS ni pide permiso de ubicación por su cuenta: los asistentes de
configuración de Survey, Point Count y ARU se abren en entrada manual con tus
coordenadas guardadas, el seguimiento GPS del Survey no se ejecuta y la
preparación de mapas sin conexión también se centra en esas coordenadas.

### Coordenadas manuales

Las coordenadas usadas cuando **Usar GPS** está desactivado. Tanto la latitud como la longitud son campos de texto editables, así que puedes **escribir** un valor exacto o **pegar** uno copiado de otra aplicación: mucho más preciso que arrastrar un control deslizante en una pantalla táctil. Introduce grados decimales (por ejemplo, `52.5200` y `13.4050`). También puedes pegar una cadena combinada `latitud, longitud` (separada por coma, punto y coma o espacio) en *cualquiera* de los campos y ambos se rellenan a la vez, que es lo que la mayoría de mapas y sitios web colocan en el portapapeles. Los valores fuera de rango o no numéricos se señalan al momento y no se guardan; los valores válidos se conservan mientras escribes. La intuición: el motivo más habitual para fijar una ubicación manual es identificar un sonido grabado en un sitio distinto de donde estás ahora, y esa ubicación suele llegar como texto desde otro lugar; escribir y pegar lo convierten en un único paso preciso. Si prefieres señalar un punto a escribir números, **Elegir en el mapa** abre el mismo selector de mapa a pantalla completa que usan las pantallas de configuración, partiendo de las coordenadas actuales, y rellena ambos campos con la ubicación que toques.

### Actualizar GPS ahora

Fuerza una nueva localización en lugar de reutilizar el último valor almacenado en caché por la aplicación. La intuición: las consultas de GPS se guardan en caché por pantalla para que una pantalla de configuración no se bloquee esperando una señal de satélite cada vez que se abre, pero esa caché puede estar desactualizada en kilómetros si has conducido a un sitio nuevo desde la última Session. Tócalo cuando te hayas desplazado y quieras que el filtro geográfico use *aquí*, y no el punto donde empezó tu mañana. Las coordenadas actuales en caché se muestran en el subtítulo, para que puedas comprobar dónde cree la aplicación que estás. Si el GPS no consigue posición en unos 10 segundos, la aplicación recurre a la última ubicación conocida que proporciona el sistema operativo y te avisa con un SnackBar para que sepas que el valor está desactualizado.

### Descargas de mapas sin conexión

Las descargas de mapas sin conexión están ocultas por ahora mientras BirdNET Live usa el servicio público de mosaicos de OpenStreetMap. OpenStreetMap admite la navegación interactiva normal por el mapa con atribución, un agente de usuario claro y caché local, pero no permite la precarga masiva ni funciones de descarga de mapas sin conexión desde `tile.openstreetmap.org`. La implementación del descargador se mantiene para una futura fuente de mosaicos que permita explícitamente paquetes sin conexión.

### Filtro de especies

- **Desactivado** — sin filtrado geográfico
- **Filtro geográfico** — excluir especies por debajo del umbral geográfico
- **Filtro geográfico adaptativo** — exigir más confianza cuanto menos común sea la especie aquí
- **Ponderación geográfica** — usar el geomodelo como señal de ponderación adicional

### Umbral del filtro geográfico

Aparece cuando está activo **Filtro geográfico** o **Ponderación geográfica**. El filtro adaptativo deduce su propio listón a partir de la mezcla local de especies, así que no tiene control deslizante.

### Cómo decide el filtro adaptativo

Gradúa la exigencia según lo común que sea una especie en tu ubicación, con los mismos niveles de abundancia que ves en la pantalla **Explorar**. Las especies del nivel *Abundante* no se filtran nunca; por debajo, la puntuación de detección necesaria sube de forma continua, y las especies que ni siquiera están en la lista local necesitan alrededor de 0,92 o más. Todo lo que puntúe 0,99 o más se conserva, diga lo que diga el geomodelo. Tampoco se filtran las especies a las que el geomodelo da 0,9 o más. Este filtro es el predeterminado.

| Nivel en tu ubicación | Puntuación de detección necesaria |
|---|---|
| Abundante | cualquiera |
| Común | ≤ 0,70 |
| Frecuente | ~0,55–0,82 |
| Infrecuente | ~0,78–0,89 |
| Escasa / Rara | ~0,83–0,92 |
| Fuera de la lista local | ~0,92–0,97 |

Como los niveles se basan en el orden, esto funciona igual en un bosque tropical muy diverso que en el Ártico. Las detecciones que sobreviven conservan su puntuación original: el geomodelo solo decide si se muestran. El objetivo es reducir falsos positivos de especies infrecuentes sin perder una grabación realmente clara de una de ellas.

## Exportación y sincronización

La sección muestra tres entradas, cada una resumiendo sus opciones: **Formatos**, **Contenido** y **Destinos de subida**. Las dos primeras abren una página con las casillas descritas abajo.

### Formatos

Marca cualquier combinación de formatos de exportación: cada guardado o compartición empaquetará todos los formatos seleccionados juntos en un único ZIP. Si eliges un solo formato sin fragmentos de audio ni informe HTML, obtendrás un archivo suelto (por ejemplo, `session.csv`) en lugar de un ZIP, por compatibilidad con versiones anteriores:

- Raven Selection Table — para usarla en Raven Pro de Cornell.
- CSV — se abre en cualquier hoja de cálculo.
- JSON — el más cómodo para el procesamiento programático; contiene todos los metadatos de la Session.
- GPX — traza y puntos de ruta para usar en herramientas cartográficas (solo tiene sentido si el GPS estaba activado).

La intuición: muchos flujos de trabajo necesitan más de un formato a la vez —un CSV para la hoja de cálculo, una tabla de Raven para quien revisa en el ordenador y un JSON para el script de análisis—. Desenredar eso con un interruptor de formato único significaba antes exportar la misma Session tres veces. Ahora marcas los tres de una vez y viajan juntos en el ZIP.

### Incluir archivos de audio

Incluir el audio guardado junto a las tablas o metadatos exportados cuando el flujo de exportación lo admita. Compartir una sola detección también sigue este ajuste: una grabación completa de la Session se recorta a las marcas de inicio y fin exactas de esa detección, mientras que una Session solo de detecciones usa su clip conservado.

### Compartir audio siempre como WAV

Solo se muestra cuando **Incluir archivos de audio** está activado. Al activarlo, las grabaciones FLAC se convierten a WAV antes de compartirlas o exportarlas. WAV es universalmente compatible, pero bastante más grande que FLAC, así que déjalo desactivado salvo que la herramienta de destino no pueda leer FLAC: algún software de análisis de escritorio antiguo y unos pocos formularios de subida todavía no pueden.

### Incluir metadatos de la app

Al activarlo, el ZIP de exportación incorpora un archivo adjunto `*.metadata.json` que describe cómo se produjo la Session: versión de BirdNET Live, identidad del modelo, los datos del clima capturados al inicio de la Session y cualquier advertencia de integridad de audio detectada durante la grabación. La intuición: esa procedencia es lo que te permite (o permite a quien revisa) reproducir o auditar una Session meses después. Desactívalo cuando quieras compartir de forma limpia solo el audio y los formatos que hayas elegido; por ejemplo, subir un único WAV a iNaturalist o eBird sin archivos específicos de la aplicación de por medio.

### Incluir informe HTML

Al activarlo, cada ZIP de exportación contiene además un archivo `<session>_report.html` junto a la tabla, los fragmentos de audio y el GPX. Ábrelo en cualquier navegador y obtendrás un resumen de la Session listo para imprimir: tarjeta de encabezado con fecha, ubicación, observador y totales; un mapa interactivo de la traza GPS y los marcadores de detección; una tarjeta por detección con la miniatura de la taxonomía de Cornell, los nombres, la etiqueta de puntuación, tu confirmación, cualquier nota que hayas escrito y el fragmento de audio original como reproductor integrado; y los ajustes de análisis utilizados. La intuición: un CSV es estupendo para procesos de análisis pero inútil para compartir con un colaborador no técnico o imprimir un resumen de campo rápido; el informe HTML cubre ese hueco con un toque. Las miniaturas de especies y los mosaicos del mapa necesitan conexión la primera vez que se abre el archivo (se obtienen en directo de la API de taxonomía de BirdNET y de OpenStreetMap), pero todo lo demás —texto, maquetación, reproducción de audio, enlaces— funciona totalmente sin conexión. Desactívalo si solo necesitas los datos en bruto y quieres un ZIP unos pocos KB más pequeño.

### Compartir solo el audio

Desmarca todos los formatos **y** el informe HTML **y** la casilla de metadatos de la aplicación, dejando solo **Incluir archivos de audio**, y Compartir entregará al panel del sistema la grabación en bruto (por ejemplo, `BirdNET_Live_…flac`) en lugar de un ZIP. Esa es la vía más directa para enviar una Session a iNaturalist, eBird o cualquier otra aplicación que espere un archivo de audio sin empaquetar. Las Sessions con varios fragmentos de detección siguen produciendo un ZIP; al compartir una sola detección se entrega ese único clip en bruto.

### Destinos de subida

Lista los lugares WebDAV a los que se puede subir una Session finalizada, por ejemplo el File Drop de Nextcloud de quien dirige el proyecto o el servidor de referencia de `tools/webdav_drop_server`. Añade uno pegando el enlace de acceso o el enlace compartido que recibiste, o escaneando el código QR del proyecto con la cámara; una dirección WebDAV normal con usuario y contraseña funciona mediante los campos avanzados. No se guarda nada hasta que la prueba de conexión se supera. La pantalla del destino tiene además **Mostrar código de acceso**, que muestra el mismo enlace como código QR (más Copiar enlace) para que un segundo teléfono se una sin escribir. La prueba crea el archivo de registro del dispositivo en el servidor, en una carpeta oculta `.birdnet-live`, y avisa cuando la credencial también puede listar la carpeta (un recurso de solo escritura es más seguro para todos) y, además, cuando ese recurso listable no tiene contraseña. Cada destino tiene su propio nombre, un interruptor «Subir solo con Wi-Fi» y otro «Subir las Sessions ARU automáticamente»; este último pone en cola cada ARU Session finalizada para ese destino sin preguntar. Para subir, toca Compartir en una Session o en una selección de la biblioteca de Sessions y marca el destino en la pestaña **Enviar a** del diálogo (una insignia en la pestaña cuenta las marcas y la lista se desplaza, así que el diálogo mantiene la misma altura con cualquier número de destinos); allí puedes desmarcar la hoja de compartir para solo subir, y los destinos marcados la última vez vienen premarcados. Las subidas en cola se ejecutan mientras la app está abierta (y, en Android, también en segundo plano cuando hay una red adecuada), se reintentan con esperas crecientes, aguardan al Wi-Fi si se les pide y muestran su estado como primera línea bajo el título de la Session en la biblioteca y como icono de nube en la revisión de la Session (toca cualquiera para ver detalles por destino, Reintentar y Quitar); la línea desaparece cuando ninguno de sus destinos sigue existiendo en los ajustes. Cada subida es un único archivo ZIP, con el nombre de la exportación de Compartir y que contiene el registro JSON de la Session más todo lo que Compartir incluiría, dentro de una carpeta con el código de ocho caracteres de este dispositivo (se muestra como **Tu ID de subida** al unirse y arriba en la lista de destinos). Allí se puede indicar un identificador de participante opcional, como nombre, correo o ID de participante; viaja en los metadatos de la subida y en el registro del dispositivo, nunca en una ruta. Volver a subir una Session sustituye ese archivo; un File Drop de Nextcloud nunca sobrescribe y conserva la copia anterior con un nombre numerado. Las subidas van en un solo sentido: no se descarga nada y borrar una Session en el dispositivo nunca la elimina del servidor. Las credenciales se guardan en el llavero del dispositivo, nunca en los datos exportados. Todo el flujo de trabajo, desde la creación del recurso compartido hasta el seguimiento de una subida, se describe en [Subidas](uploads.md). Motivo: los proyectos de campo recogen datos de muchos teléfonos, y un único enlace pegado con una prueba verificada evita casi todos los errores de configuración. Consulta la incidencia #284.


### Copia de seguridad del dispositivo

Si está activado, la copia de seguridad de Android (por ejemplo, en tu cuenta de Google) y la transferencia a un teléfono nuevo incluyen tus ajustes. Las Sessions, las grabaciones y los destinos de subida no se incluyen. Desactívalo para dejar todo fuera de la copia.

## Privacidad

Esta sección controla **a qué servicios de terceros puede contactar BirdNET Live en tu nombre**. La inferencia en sí se ejecuta íntegramente en tu dispositivo: estos interruptores solo rigen funciones de red opcionales que enriquecen la experiencia. Los tres interruptores están **desactivados de forma predeterminada** en una instalación nueva; no sale nada hacia fuera hasta que tú lo autorizas. La intuición: cada interruptor se limita a un servicio concreto y a un beneficio concreto, así que puedes habilitar exactamente lo que te resulte útil en tu trabajo y nada más.

### Permitir mosaicos del mapa

Necesario para cualquier mapa interactivo de la aplicación (el selector de ubicación, el mapa en directo de Survey y el mapa de la Session). Al activarlo, los componentes de mapa obtienen mosaicos ráster de los servidores públicos de **OpenStreetMap**; las peticiones de coordenadas de mosaicos revelan qué zona del mundo estás viendo. Los mosaicos se almacenan localmente en caché hasta seis meses, con un tope de 6000 mosaicos para que las consultas repetidas de mapa sigan siendo eficientes sin crecer sin límite. Activarlo habilita también **Permitir búsqueda de nombre del lugar**, porque la mayoría de quienes cargan mapas esperan que las Sessions muestren además nombres de lugar legibles. Después puedes desactivar por separado la búsqueda de nombres de lugar. Cuando los mosaicos del mapa están desactivados, cada pantalla de mapa recurre a una tarjeta de marcador de posición, de modo que el resto de la aplicación sigue funcionando sin fugas a la red.

### Permitir búsqueda de nombre del lugar

Al activarlo, la aplicación envía tus coordenadas registradas al servicio **Nominatim de OpenStreetMap** para resolver un nombre de lugar corto (por ejemplo, *«Berlín, Alemania»*) que se muestra junto a la Session en la biblioteca de Sessions y en la revisión de la Session. La intuición: las coordenadas numéricas son precisas pero difíciles de leer de un vistazo al recorrer una lista larga de Sessions; un nombre de lugar convierte la lista en algo legible al instante. Al desactivarlo, las Sessions muestran solo la latitud y longitud en bruto, y nunca se contacta con Nominatim.

### Permitir consulta del clima

Al activarlo, cada Session guardada captura mediante **Open-Meteo** una instantánea puntual de las condiciones locales (temperatura, precipitación, viento, nubosidad) en las coordenadas de grabación y la hora de finalización. La instantánea aparece en la revisión de la Session bajo la fila de ubicación y se refleja en la exportación JSON, el bloque de metadatos de la Session y el informe HTML. La intuición: el clima es uno de los predictores más fuertes de la actividad de las aves, y capturarlo automáticamente —sin que tengas que acordarte de consultar otra aplicación— convierte cada Session en un registro más completo. Open-Meteo es un servicio gratuito y no requiere cuenta ni clave de API. Al desactivarlo, no se obtienen ni se guardan datos del clima. La configuración de Point Count y Survey también muestra una tarjeta de clima compacta cerca de los controles de ubicación: pide este consentimiento solo cuando hace falta, muestra el resultado como icono + temperatura + viento una vez habilitado, y reutiliza la misma instantánea en caché al guardar la Session.

## Acerca de

La fila **Acerca de** abre la pantalla de información dentro de la aplicación.

## Zona de peligro

### Restablecer introducción

Vuelve a mostrar la secuencia de introducción la próxima vez que se inicie la aplicación.

### Restablecer todos los ajustes

Devuelve cada preferencia de esta pantalla a su valor predeterminado. Las Sessions, grabaciones, notas de voz, exportaciones y los mosaicos del mapa en caché se mantienen intactos: solo se borran las preferencias guardadas (controles deslizantes, interruptores, opciones de selección). La aplicación se cierra tras la confirmación para que los nuevos valores predeterminados surtan efecto en el siguiente inicio.

Útil cuando no estás seguro de qué control moviste y algo dejó de funcionar, o cuando entregas el dispositivo a otra persona y quieres una configuración limpia sin perder los datos que has recogido.

### Eliminar todos los datos

Elimina de forma permanente Sessions, detecciones, grabaciones, notas de voz, listas de especies personalizadas, preferencias guardadas y los datos en caché de mapas, nombres de lugar, clima, reproducción, revisión y compartición. El diálogo de confirmación exige escribir `DELETE` y después cierra la aplicación, de modo que el siguiente inicio parta de un estado local limpio.

Úsalo antes de entregar un dispositivo a otro observador, retirar un teléfono de campo o eliminar de la aplicación el historial vinculado a ubicaciones. Exporta antes todo lo que necesites; esta acción no se puede deshacer.

## Parámetros específicos de cada flujo fuera de Ajustes

Algunos parámetros se configuran en sus propias pantallas de configuración en lugar de en la pantalla de Ajustes compartida.

- [Modo Point Count](point-count-mode.md) tiene su propia configuración de duración y ubicación. Elige 3, 5, 10, 15, 20, 25 o 30 minutos según tu protocolo; se recuerda la última elección y el valor predeterminado es 5 minutos.
- [Modo Survey](survey-mode.md) tiene su propia pantalla de parámetros de muestreo.
- [Análisis de archivos](file-analysis.md) tiene su propio paso de parámetros de análisis.

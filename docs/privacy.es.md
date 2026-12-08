# Política de Privacidad de BirdNET Live

**Última actualización:** 7 de diciembre de 2026

Esta Política de Privacidad se aplica a **BirdNET Live** (la **app**). La app es desarrollada y ofrecida por **BirdNET-Team** (el **desarrollador**, **nosotros** o **nuestro**).

## Identidad de la app y del desarrollador

| | |
|---|---|
| **Nombre de la app** | BirdNET Live |
| **Nombre del desarrollador** | BirdNET-Team |
| **Contacto de privacidad** | [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu) |
| **Responsable del tratamiento** | Technische Universität Chemnitz, Straße der Nationen 62, 09111 Chemnitz, Alemania |
| **Delegado de protección de datos** | [datenschutzbeauftragter@tu-chemnitz.de](mailto:datenschutzbeauftragter@tu-chemnitz.de) · [tu-chemnitz.de/rektorat/dsb](https://www.tu-chemnitz.de/rektorat/dsb/) |

BirdNET-Team proporciona esta política en su propio nombre. En ella se explica cómo BirdNET Live protege y trata la información personal.

## Procesamiento en el dispositivo

Todo el análisis de audio y la identificación de especies de aves ocurren **completamente en su dispositivo**. La app usa dos modelos de redes neuronales que se ejecutan localmente:

- **Clasificador de audio BirdNET+** — analiza el audio del micrófono para identificar especies de aves.
- **Geomodelo BirdNET** — predice qué especies son probables en su ubicación y época del año.

Ningún dato de audio se transmite jamás a servidores externos.

## Tratamiento de información personal

BirdNET-Team no opera un backend para la app y no recibe a través de BirdNET Live sus grabaciones, ubicación, datos de Session ni otra información personal. La app no tiene cuentas de usuario, publicidad, analítica, seguimiento ni telemetría. Sí procesa audio y ubicación en su dispositivo y, solo cuando usted activa una función de red opcional, envía la información descrita en **Recursos Externos** directamente al proveedor externo indicado o, solo cuando usted añade uno y decide subir, los datos de Session descritos en **Destinos de subida** directamente al servidor de quien organiza un proyecto.

### Datos almacenados localmente en su dispositivo:

| Tipo de dato | Propósito | Almacenamiento |
|--------------|-----------|----------------|
| Grabaciones de audio | Identificación de aves, reproducción, exportación | Archivos locales |
| Resultados de detección | Especies, confianza, marcas de tiempo | Archivos JSON de sesión locales |
| Coordenadas GPS | Geoetiquetado de detecciones, trazas de Survey, predicciones del geomodelo | Archivos JSON de sesión locales |
| Metadatos de sesión | Historial de sesiones, revisión, exportación | Archivos JSON de sesión locales |
| Instantánea meteorológica (opcional) | Captura puntual de temperatura, precipitación, viento, nubosidad y código del tiempo por sesión cuando **Permitir consulta del clima** está activo | Archivos JSON de sesión locales |
| Ajustes de la app | Preferencias del usuario | SharedPreferences |

Si activa la copia de seguridad del dispositivo (por ejemplo, la copia de seguridad de Android en Google Drive o la copia de seguridad de iCloud), el sistema operativo puede incluir estos datos locales en la copia, bajo su cuenta con ese proveedor. En Android, la copia de seguridad solo contiene el archivo de ajustes de BirdNET Live (las preferencias y lo que se guarda con ellas: el último nombre de observador, el ID de subida y el identificador de participante, las especies detectadas hasta ahora y los nombres de lugar y datos meteorológicos en caché), no las Sessions, las grabaciones ni los destinos de subida; desactivando **Ajustes → Exportación y sincronización → Copia de seguridad del dispositivo** también los ajustes quedan fuera.

### Datos offline integrados

Las imágenes, descripciones y datos taxonómicos de las especies están **integrados en la app** y se cargan desde recursos locales. No se realizan solicitudes de red para obtener información de especies.

## Recursos Externos

La app puede acceder a los siguientes recursos externos. Cada recurso está controlado por un interruptor independiente bajo **Ajustes → Privacidad**, y **los tres están desactivados por defecto** en una instalación nueva. Nada sale de su dispositivo hasta que usted lo permita.

| Recurso | Propósito | Controlado por | Enviado en cada solicitud |
|---------|-----------|----------------|---------------------------|
| Mosaicos de mapa (OpenStreetMap Foundation) | Mapa base para el selector de ubicación, el mapa en vivo de Survey y el mapa de la Session | **Ajustes → Privacidad → Permitir mosaicos del mapa** | Coordenadas de mosaico `(z, x, y)`, su dirección IP como parte de la conexión de red y el user-agent de BirdNET Live |
| Geocodificación inversa (Nominatim de OpenStreetMap Foundation) | Resolver coordenadas GPS en un nombre de lugar legible (p. ej. “Madrid, España”) para mostrar en la Session | **Ajustes → Privacidad → Permitir búsqueda de nombre del lugar** | La latitud/longitud de la Session, su dirección IP como parte de la conexión de red y el user-agent de BirdNET Live |
| Instantánea meteorológica (OpenMeteo GmbH) | Captura puntual de las condiciones locales (temperatura, precipitación, viento, nubosidad, código WMO) en las coordenadas de grabación y la hora de fin | **Ajustes → Privacidad → Permitir consulta del clima** | La latitud/longitud y hora de fin de la Session, su dirección IP como parte de la conexión de red y el user-agent de BirdNET Live |

Las solicitudes de mosaicos de mapa son solicitudes HTTPS GET a `tile.openstreetmap.org`. Las coordenadas identifican la zona del mapa visualizada. Como cualquier solicitud directa por Internet, también exponen su dirección IP al proveedor.

Las solicitudes de geocodificación inversa envían la latitud y longitud de la sesión a `nominatim.openstreetmap.org` por HTTPS, junto con el user-agent de BirdNET Live tal como exige la [Política de uso de Nominatim](https://operations.osmfoundation.org/policies/nominatim/). El nombre de lugar resuelto se almacena localmente con la sesión, de modo que una sesión solo se geocodifica una vez. No se realiza ninguna solicitud si la sesión no tiene coordenadas GPS o el dispositivo está sin conexión.

Las solicitudes meteorológicas envían la latitud/longitud de la sesión y la marca temporal de fin a `api.open-meteo.com` por HTTPS, junto con el user-agent de BirdNET Live. [Open-Meteo](https://open-meteo.com/) es un servicio gratuito y no requiere ni cuenta ni clave API. La instantánea meteorológica devuelta se almacena localmente con la sesión y también se escribe en la exportación JSON, en el bloque `metadata.json` por sesión y en el informe HTML.

Las solicitudes de nombre de lugar y de tiempo meteorológico envían las coordenadas redondeadas a dos decimales (aprox. 1 km); la posición exacta permanece en su dispositivo. Las solicitudes de nombre de lugar envían además el idioma de la app, para que el nombre se devuelva en ese idioma. El tiempo de las Session con más de 90 días procede de `archive-api.open-meteo.com`.

**Tratamiento y retención por terceros:** BirdNET-Team no opera estos servicios ni recibe los datos de sus solicitudes. OpenStreetMap Foundation puede tratar datos de acceso a la red y detalles de las solicitudes conforme a su [Política de Privacidad](https://osmfoundation.org/wiki/Privacy_Policy). Open-Meteo indica que los registros de su API gratuita pueden contener direcciones IP y coordenadas geográficas y que se eliminan tras 90 días; consulte sus [Términos y Privacidad](https://open-meteo.com/en/terms). Estos proveedores pueden tratar datos en otros países. Los valores devueltos se guardan localmente en la Session y solo se incluyen en una exportación cuando usted la crea.

**Revocación:** puede desactivar cualquiera de los tres servicios en cualquier momento bajo **Ajustes → Privacidad**. Los nombres de lugar e instantáneas meteorológicas ya almacenados localmente permanecen adjuntos a las sesiones donde se capturaron; elimine esas sesiones desde Session Library o use **Ajustes → Zona de peligro → Eliminar todos los datos** para eliminar esos datos históricos.

**No se realizan otras solicitudes de red.** La app funciona completamente sin conexión.

## Enlaces externos

BirdNET Live incluye enlaces a sitios web de terceros que usted puede abrir — por ejemplo, las páginas de **eBird**, **iNaturalist** y **Wikipedia** de una especie y el enlace de audio *«Escucha esta especie en eBird»* en la vista de especie, además de enlaces al sitio del proyecto BirdNET, el código fuente, la guía de usuario y la página de donaciones en la pantalla **Acerca de**. Los enlaces que salen de la app están marcados con un icono de enlace externo (↗) para que pueda reconocerlos antes de tocarlos.

Mientras un enlace solo se muestra no se envía nada, y ningún enlace externo se abre automáticamente: el navegador se abre solo cuando usted lo toca. Al hacerlo, el enlace se abre en el navegador predeterminado de su dispositivo y sale de BirdNET Live. El destino lo gestiona un tercero y se rige por **su propia** política de privacidad y condiciones, no por esta. Esos sitios pueden recopilar de forma independiente información sobre su visita —por ejemplo su dirección IP, datos del dispositivo o del navegador y su forma de interactuar con sus páginas— y establecer sus propias cookies. No controlamos ni nos responsabilizamos del contenido ni de las prácticas de datos de los sitios externos; le recomendamos revisar la política de privacidad de cada sitio.

## GPS y Ubicación

La app usa la ubicación GPS para:

- **Filtrado de especies** — predecir qué especies son probables en su ubicación.
- **Modo Survey** — registrar trazas GPS y geoetiquetar detecciones a lo largo de un transecto.
- **Modo Point count** — etiquetar la ubicación de la observación.

Los datos GPS se almacenan localmente y se incluyen en las exportaciones solo cuando usted comparte o exporta explícitamente una sesión. El acceso a la ubicación requiere su permiso y puede revocarse en cualquier momento desde los ajustes del sistema.

Si permite el acceso a la ubicación en todo momento, la app también registra su posición durante un Survey con la pantalla apagada o en segundo plano. Este recorrido se almacena localmente como el resto de los datos de ubicación.

## Exportación de datos

Puede exportar los datos de sesión en varios formatos (Raven Selection Tables, CSV, JSON, GPX) y marcar cualquier combinación de formatos a la vez bajo **Ajustes → Exportación y sincronización → Formatos**; los formatos seleccionados se agrupan en un único ZIP junto con los clips de audio y el informe HTML autónomo opcional. Las exportaciones se generan localmente y se comparten mediante la hoja de compartir del sistema. La app no sube los datos de exportación a ningún servidor, salvo a los destinos de subida que usted mismo haya añadido (véase más abajo). Las exportaciones y las subidas indican además el modelo del dispositivo, la versión del sistema operativo y la versión de la app.

Un informe HTML que contiene un mapa carga, al abrirse en un navegador, la biblioteca de mapas (Leaflet, desde `unpkg.com`) y teselas de mapa (desde `tile.openstreetmap.org`), lo que revela a esos servicios la dirección IP de quien lo abre. Sin conexión a internet, el informe funciona sin el mapa. Las imágenes de especies del informe se cargan desde `birdnet.cornell.edu`, el servidor de taxonomía de BirdNET, que de ese modo también conoce esa dirección IP y qué especies muestra el informe.

## Destinos de subida

Bajo **Ajustes → Exportación y sincronización → Destinos de subida** puede añadir la carpeta WebDAV de un proyecto, normalmente un File Drop de Nextcloud que quien organiza el proyecto ha compartido con usted como enlace o código QR. No se sube nada hasta que añade un destino y después lo marca en el diálogo de Compartir, o activa las subidas automáticas de las Sessions ARU. Las subidas van directamente de su dispositivo al servidor del organizador mediante HTTPS. BirdNET-Team no opera ningún servidor intermedio y no recibe nada.

Una subida contiene lo mismo que una compartición: el registro JSON de la Session (detecciones, horas, coordenadas y, si se indicaron, los nombres del observador y del lugar), el audio, las tablas y el informe que haya marcado, el ID de subida de su dispositivo y el identificador de participante que haya introducido, si lo hay. La credencial del destino se almacena en el llavero del dispositivo.

Los destinos los gestionan los organizadores de los proyectos, no BirdNET-Team, bajo sus propias normas de privacidad y seguridad. Pregunte al organizador quién puede leer los datos y cuánto tiempo se conservan. Usted es responsable de lo que sube: no envíe datos que considere privados o confidenciales, o que no pueda transmitir. La app nunca descarga ni borra nada de un destino, y eliminar una Session en su dispositivo no elimina las copias subidas.

## Eliminación de datos

Las sesiones individuales y sus grabaciones pueden eliminarse desde Session Library. Para borrar desde dentro de la app las sesiones locales, grabaciones, notas de voz, listas de especies personalizadas, preferencias y cachés de BirdNET Live, use **Ajustes → Zona de peligro → Eliminar todos los datos**. También puede borrar el almacenamiento de la app BirdNET Live en los ajustes de su sistema operativo o desinstalar la app.

## Base jurídica y sus derechos

BirdNET-Team no recibe datos personales a través de la app, por lo que no conserva nada sobre usted que pueda comunicar, rectificar o suprimir; los datos permanecen en su dispositivo y bajo su control. Las consultas opcionales de **Recursos Externos** y las subidas a un destino de subida solo se realizan con su consentimiento (art. 6.1.a del RGPD). Puede retirarlo en cualquier momento desactivando la función o eliminando el destino; esto no afecta al tratamiento anterior.

Conforme al RGPD, tiene derecho de acceso, rectificación, supresión, limitación del tratamiento, portabilidad de los datos y oposición. Para los datos ya enviados a un servicio de terceros o a un destino de subida, diríjase a ese proveedor o al organizador del proyecto. También puede presentar una reclamación ante una autoridad de control de protección de datos, por ejemplo la [Comisionada de Protección de Datos y Transparencia de Sajonia](https://www.datenschutz.sachsen.de/).

## Contacto

Para preguntas sobre privacidad: [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu)

# Mapa, minimap y ventanas móviles

El modo integrado utiliza el Minimap nativo existente dentro de Carbonito, con el antiguo soporte ElvUI oculto y el muelle de botones de Carbonite habilitado. El escaneo de botones puede tardar unos segundos después de iniciar sesión. El cambio de minimapa nativa o la propiedad del botón todavía puede requerir una recarga; estos ajustes están separados de los controles de fila y tamaño de punk-window.

Después de que lleguen las primeras coordenadas válidas del jugador, el mapa se acerca a la zona actual, se centra en su carácter y permite al jugador seguir. Un mapa mundial abierto retrasa esta acción inicial. El jugador que sigue controla el centro del mapa; el escalado automático controla la cantidad de área visible. Si el mapa muestra el área equivocada, verifique el modo seguir, la zona seleccionada y cualquier panning manual.

La minimapa docked tiene un límite de tamaño. La superposición nativa colocada sobre el mapa mundial conserva su escala coordinada mundial para que terrenos y marcadores permanezcan alineados.

Para mover la ventana punk, abra /mcr -> Detección de Punk, apague la ventana de bloqueo exterior combate, arrastre su título o una zona fronteriza libre con el botón izquierdo del ratón, y cierre de nuevo. Las filas de jugadores están apuntando botones. El menú de ventana ofrece escalada. Las filas visibles, la anchura de ventana y la altura de las filas están disponibles directamente bajo la detección de Punk y no requieren una recarga. La geometría de botones protegidos y las actualizaciones de objetivos esperan hasta que finalice el combate.


SOCIAL ENHANCED: UN ESTANDALON MOVABLE
/mcr social se abre socialmente mejorado directamente. Permitir Usar mejor ventana social bajo Social y compartir primero; cambiar esa inicialización requiere una recarga. El grupo de ventana Social también proporciona Open y una acción de diseño de ventanas de Reset confirmada.

Arrastre la barra de título para mover; utilice el agarre inferior derecha o un edge/corner para redimensionar. El predeterminado normal es de 740 por 580 unidades UI, con un mínimo de 560 en 520 en pantallas ordinarias; los límites se adaptan a lienzos más pequeños de la interfaz. La fijación de pantalla ayuda a mantener la ventana accesible. Desbloquear el menú de la ventana nativa si arrastrar es deshabilitado. Moving/resizing está bloqueado en combate, y se solicita la apertura/reparenting se aplazará hasta fines de combate.

Pals/Punks las columnas siguen el ancho de la ventana./Who/Guild/Chat/Raid tamaño para llenar el espacio disponible, adaptando columnas, pergaminos y recuentos visibles de fila mientras conserva el tamaño de la fuente. El duplicado interior X está oculto; el exterior X y Escape cierra la ventana independiente. Liberar el marco nativo Amigos restaura su escala original, anclas y botón cercano.

Se mantiene el tamaño y la colocación personalizados. Sólo el predeterminado de media pantalla hereditario reconocible recibe un tamaño compacto de una sola vez, conservando su ubicación. Reiniciar centros explícitamente y restablece esta ventana solamente; otros mapas y búsqueda personal/attacker history se conservan. El módulo de posiciones RUIS Carbonite todavía puede transferir la geometría NxSocial; si un tamaño del seguidor mantiene revertir, ajustar y capturarlo en la fuente configurada.

SOCIAL CONTENT: USING THE AVAILABLE SPACE
Amigos, Quien, Culpa, Chat y Contenido Raid sigue el tamaño de la ventana exterior. Esto redimensiona los paneles, columnas, miradores de desplazamiento y anclas de control; no agranda las fuentes ni escala toda la IU Blizzard.

Culpa y quién muestra más filas cuando el espacio vertical permite, capped a 50, utilizando desplazamiento nativo. Jugador de la culpa/status las vistas conservan los padres de fila separados y piscinas. Amigos utiliza el mecanismo de lista dinámica del cliente con al menos 64 ranuras reutilizables de fila. Los diseños de Ignore y Channel también se adaptan. Se mantienen las acciones y los permisos existentes de botones.

Raid organiza los ocho grupos en una red de dos o cuatro columnas según la relación de aspecto disponible. Los 40 botones originales de los miembros siguen sus ranuras nativas; drag/drop y las acciones de redada se mantienen. La geometría protegida se aplazará durante el combate. Carga a pedido Blizzard_RaidUI recibe ganchos de diseño cuando está disponible.

Liberar la ventana nativa restaura dimensiones originales, anclas, límites de fila y estado de desplazamiento dinámico; las filas adicionales permanecen ocultas para reutilizar. NxSocial size/position se mantiene y el adaptador existente de posiciones RUIS Carbonite sigue siendo utilizable. Abra /mcr social y redimensione la frontera exterior para rebosar las páginas internas.

SOCIAL HEADERS AND RESIZE GRIP Friends/Ignore/Pending Las pestañas ocupan su propia fila superior, con controles de estado y contenido de lista abajo. Los controles sin conexión de Guild se sientan a la izquierda; la flecha y etiqueta del interruptor de visión tienen un área derecha independiente. Texto encabezado por columna y texto de datos comparten sus bordes izquierdos. Botón heredadoTexto y anclas internas de panel son reposicionados junto con sus marcos externos.

Arrastre el agarre inferior derecho visible con el botón izquierdo del ratón para cambiar el tamaño. Liberando las dimensiones de las tiendas en el diseño nativo NxSocial; border/title-bar interacciones permanecen disponibles. Una ventana cerrada no puede ser redimensionada con el agarre. El redimensionamiento protegido no puede comenzar en combate; el acabado de una arrastre existente se puede aplazar hasta fines de combate. Un solo agarre se reutiliza en las aberturas.

Posición existente y dimensiones personalizadas se mantienen. Liberando la ventana social nativa restaura los anclajes interiores originales y la alineación de texto. Mantenga la configuración guardada personal al actualizar. /mcr social abre la ventana.

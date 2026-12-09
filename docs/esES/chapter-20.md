# Botones Minimap: tamaño, espaciamiento y diseño

Clic izquierdo: mapa. Clic derecho: ajustes ElvUI. Clic central: Guide. El botón del minimapa no tiene menú contextual. Las herramientas existentes están disponibles mediante botones en Herramientas y accesos directos de los ajustes del addon.

MOVIMIENTO Y POSICIÓN
En /mcr buttons seleccione Mover botones. Arrastre el anclaje de botones Carbonita en ElvUI modo de movimiento, y luego utilice el botón de bloqueo nativo. El lanzador C y la bandeja se mueven juntos; la posición se guarda en el perfil ElvUI. La posición del botón de reiniciar sólo restaura la posición superior derecha; el diseño del botón Reset restaura los tamaños/gapsX/shape. El movimiento es deshabilitado en combate. Cerca de los bordes izquierdo y inferior, la bandeja crece hacia el interior de la pantalla.

MINIMAP BUTTONS SETTINGs
/mcr buttons abre los botones ElvUI Carbonite Revisited / Minimap directamente. También puede seleccionar esa página bajo /mcr. Controles de tamaño Icon botones recogidos: 16–48 Unidades UI, por defecto 28. Gap entre iconos es el espacio entre los bordes de botones: 0–20, predeterminado 0. Gap debajo Carbonite es el espacio debajo del botón principal: 0–32, predeterminado 0. El tamaño del botón de carbono es 28–64, por defecto 44. No se añade margen de contenedor oculto. Ejemplo de columna compacta: tamaño de icono 28, ambos controles Gap 0, Tamaño del botón Carbonito 44.

LAYOUT
Lanzamiento de configuración predeterminado a Vertical (down), siguiendo el botón C hacia abajo. Horizontal (izquierda) se extiende a la izquierda; Grid utiliza columnas de rejilla de lanzadores, de 1 a 6, predeterminado 4. El selector de columna está activo sólo para Grid. Los diseños envuelven una nueva columna a la izquierda o una nueva fila abajo en los bordes de pantalla. Los botones visibles conservan su orden relativo; las entradas ocultas o eliminadas no dejan ranuras vacías. Los pines de mapa, POIs, nodos y marcadores de búsqueda no son lanzadores addon.

APPLY AND RESET Los cambios aparecen inmediatamente fuera de combate sin recargar. Durante el combate sólo los cambios de valor del perfil guardado; actualizaciones de geometría del marco después. ElvUI Perfil. El diseño de botones de reiniciar restaura tamaños, brechas y distribución vertical al tiempo que conserva el orden de iconos, las preferencias de estado ampliado y visibilidad./column/spacing se conservan los datos; los controles de esta página rigen la nueva bandeja.

EXPAND AND VISIBILITY
El botón + se expande y - colapsa la bandeja. Camiseta-izquierda-haga clic en Carbonito hace lo mismo. La bandeja comienza expandida y recuerda su elección. El botón principal, los contenedores de remolacha y bandeja no tienen un fondo de panel negro. Esconder bandeja de lanzadera esconde la bandeja y la remolacha; Mostrar botón de minimapa Carbonita controla por separado el lanzador principal. La gestión de disabling restaura a los padres originales, anclas, escala y capas. /mcr status también reporta tamaños y huecos configurados.

AUTOMATIC LAUNCHER ORDER
El gran botón Carbonito permanece separado. El reloj permanece inmediatamente debajo de él, con el texto normal del perfil y sus propias dimensiones; está fuera de la pequeña bandeja del icono y sigue siendo visible cuando se colapsa si el reloj nativo está habilitado. Orden de bandeja es Calendario, Mapa, Indicador de correo, indicador Dungeon Finder, addons propios Mortoize, y otros lanzadores. Oculto Mail/Dungeon Finder u otros botones no consumen espacio y recuperan su prioridad cuando se muestran de nuevo.

Los addons propios son identificados por los nombres de lanzamiento reales/broker y la familia Mortoize, no cada plugin ElvUI. Ejemplos incluyen GRM, GearLens, GuildDKP, Auctions, Raid Cooldowns, Raid Fails y DeathRollMate cuando sus lanzadores son visibles y coleccionables. No se crea ningún icono extra para un addon sin un lanzador.

El orden guardado existente se mantiene dentro de cada grupo. Los propios iconos de carga tardía también preceden a los lanzadores de terceros; el recanning y los cambios de perfil permanecen estables. Las prioridades se aplican en cada diseño y perfil. Vertical crece, mientras que Horizontal/Grid preservan el mismo orden lógico con envoltura existente de bordes de pantalla. Tamaño, brechas, posición y estilo host transparente se conservan. Combate pospone acuerdo; las acciones de clic original y los estados del indicador permanecen inalterados.

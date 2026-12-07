# Posición de mapa, zona y planta de instancia

PLAYER POSITION AND VIEW
Su posición es independiente del mapa que está navegando. El muestreo de jugadores lee la zona real y restaura el mapa y el suelo nativo seleccionados. La navegación por un mapa mundial de Blizzard abierto no está sobrecargada.

DATOS IVALADOS O DE CONOTO
Una muestra cero o inválida no es una posición en vivo. La flecha del jugador está oculta y sigue/navigation espera una muestra válida. /mcr status reports la zona, mapa de muestra, suelo y preparación. Revise estos después de la zonificación o teletransportación.

PARTY AND RAID
Posiciones de jugadores y miembros del grupo tienen fuentes distintas. El formato de mensaje Carbonito existente se mantiene; el receptor acepta campos numéricos dotados por espacio y suelos de instancia codificados. Los miembros en otro piso no se colocan en el mismo XY en el suelo actual. Las posiciones de los pares no se hacen como en vivo.

SEGUIMIENTO DE LA INSTANCIA: EL CULLING OF STRATHOLME
El suelo de instancia física se verifica independientemente del piso navegado. Las dos páginas de mapas CoT tienen diferentes offsets de baldosas; el jugador y los pines party/raid, los destinos centrados en mapas y guardados ahora utilizan esos mismos offsets. Con el jugador que sigue habilitado, el mapa vuelve al piso actual. Apagando el escalado automático mantiene zoom mientras se centra en un cambio de piso. Seguir y arrastrar preserva el piso seleccionado. Un mapa mundial abierto Blizzard se deja solo. Una instancia estable se reverifica después de al menos medio segundo; zona, subzona, archivo y cambios en el suelo seleccionado invalidan inmediatamente. Los suelos inválidos o no soportados no pueden producir una posición verificada.

Si el mapa y la minimap no están de acuerdo otra vez, corre /mcr status mapa reporta real/view/sample/floor/ready/issue. Instance reporta el archivo de mapa nativo, planta seleccionada, identificación de obras de arte y seguir/automatic- Ajustes de escalada. El arte seguido debe pertenecer a la instancia física. Las pruebas sin línea no reemplazan los cheques del servidor real/client map respuestas.

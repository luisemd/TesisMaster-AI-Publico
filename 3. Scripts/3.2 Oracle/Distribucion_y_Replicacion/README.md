# Oracle XE: fragmentación y copia asincrónica por sondeo

Diseño compatible con las columnas del `2. Tablas.sql` del ZIP revisado. Se mantienen las siete tablas originales y las vistas de universidad. El proceso externo lee `TESIS` como propietario en XEPDB1 y copia dos fragmentos horizontales a tablas `TESIS_FRAGMENTO` en destinos independientes. A recibe `en_desarrollo`; B recibe otros estados y NULL. Replica el contenido periódicamente, incluidos cambios y eliminaciones, mediante reemplazo de instantánea; NO es Data Guard, GoldenGate, CDC ni replicación nativa de redo. No replica las otras seis tablas. No se necesita licencia de esas herramientas.

## Preparación posterior
- Dos instancias o PDB destino separadas (para evidencia multinodo, instancias en hosts/contenedores independientes) con usuarios propietarios dedicados, CREATE SESSION, CREATE TABLE y cuota suficiente; no usar cuentas administrativas. Usar nombres de servicio y usuarios reales. Configurar TLS/red protegida si corresponde.
- Ejecutar 01 en cada destino vacío; no ejecutar en origen. Se crea tabla sin FK externas porque solo se replica tesis.
- Instalar `python -m pip install -r requirements.txt`.
- Ejecutar `python 02_Replicar_fragmentos.py --una-vez` para primera copia; para sondeo continuo `python 02_Replicar_fragmentos.py --intervalo 30`. Introducir DSN, usuarios y contraseñas localmente. No se almacenan credenciales. El script borra exclusivamente TESIS_FRAGMENTO de los dos destinos confirmados, no TESIS original.
- Ejecutar 03 en los destinos y comparar conteos e IDs de la fuente tras un ciclo estable. Documentar con evidencia de los endpoints y propagación de cambios controlados posteriormente.

Limitaciones: copia completa por ciclo, adecuada para 500 tesis, no para grandes volúmenes. Cada destino confirma en una transacción independiente; si falla entre ambos commits puede existir una diferencia temporal que se corrige al repetir el ciclo. No hay commit distribuido. Los destinos deben ser de solo lectura para aplicaciones. Con los datos actuales B puede estar vacío. El script y la sintaxis se prepararon a partir del DDL, no se ejecutaron en Oracle.

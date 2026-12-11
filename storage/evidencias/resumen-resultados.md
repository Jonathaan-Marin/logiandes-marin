# Resultados experimentales - Tarea 4

| Indicador | Resultado |
|---|---|
| Servidores EC2 | 7 |
| Nodos MinIO | 4 |
| Capacidad bruta | 40 GiB |
| Capacidad teorica EC:2 | 20 GiB |
| Buckets | 3 |
| Certificados finales | 11 |
| Claves KMS | 5 |
| Objetos originales verificados | 1431/1431 |
| Objetos nuevos SSE-KMS | 2601/2601 |
| Objetos evaluados | 4032 |
| Pruebas negativas IAM | 10/10 |
| Primera restauracion PITR | Exitosa |
| Segunda restauracion | Exitosa |
| Restauracion de archivos | 6.698 segundos |
| Restauracion y validacion | 9 segundos |
| Registros recuperados | 100/100 |
| Registro de control | 1/1 |
| SHA256 tablas evaluadas | Coincidente |

## Alcance

Los resultados corresponden al laboratorio academico.

La prueba de disponibilidad consistio en detener un nodo
MinIO y comprobar continuidad de lectura y escritura.

Los resultados IAM fueron reclasificados a partir de las
respuestas originales, conservando la evidencia previa.

Los tiempos de restauracion no representan un RTO
integral de una interrupcion productiva.

La validacion SSE-KMS cubre los objetos actuales
evaluados, no todas sus versiones historicas.

## Evidencias

Los registros originales completos se conservan fuera
del repositorio publico para evitar exponer informacion
operativa o credenciales.

Se publica unicamente evidencia seleccionada y revisada.

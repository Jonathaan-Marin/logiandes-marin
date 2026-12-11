# ADR 0005 - Residencia de datos de LogiAndes

- Autor: Jonathaan Steven Marin Romero
- Proyecto: LogiAndes
- Estado: Propuesto para produccion
- Referencia: Tarea 4

## 1. Contexto

LogiAndes administra informacion de clientes, pedidos,
facturacion, seguimiento logistico, documentos y respaldos.

El laboratorio de almacenamiento distribuido se implemento
en AWS us-east-2, Estados Unidos, utilizando MinIO, Vault,
KES, PostgreSQL y pgBackRest.

La ubicacion del laboratorio no representa una decision
definitiva sobre la residencia de datos productivos.

## 2. Requerimientos

- Confidencialidad, integridad y disponibilidad.
- Clasificacion de datos personales y operativos.
- Cifrado en transito y almacenamiento.
- Separacion de claves por dominio.
- Control de acceso mediante minimo privilegio.
- Trazabilidad de accesos y operaciones.
- Recuperacion ante desastres.
- Evaluacion de transferencias internacionales.
- Retencion y eliminacion conforme a obligaciones aplicables.

## 3. Alternativas consideradas

### A. Infraestructura en Ecuador

Ventajas:

- Control directo de residencia.
- Menor dependencia internacional.
- Custodia local de claves.

Desventajas:

- Mayor inversion inicial.
- Necesidad de infraestructura redundante.
- Complejidad de recuperacion ante desastres.

### B. Nube internacional

Ventajas:

- Escalabilidad.
- Disponibilidad de regiones alternativas.
- Servicios de infraestructura bajo demanda.

Desventajas:

- Transferencias internacionales de datos.
- Dependencia del proveedor.
- Necesidad de evaluar jurisdiccion y contratos.

### C. Arquitectura hibrida

Ventajas:

- Control local de informacion sensible.
- Recuperacion externa mediante respaldos cifrados.
- Separacion entre almacenamiento y custodia de claves.
- Flexibilidad operativa.

Desventajas:

- Mayor complejidad de administracion.
- Necesidad de conectividad segura.
- Coordinacion de politicas entre entornos.

## 4. Matriz de decision

Escala: 1 desfavorable, 5 favorable.

| Criterio | Peso | Ecuador | Internacional | Hibrida |
|---|---:|---:|---:|---:|
| Residencia | 25% | 5 | 2 | 4 |
| Seguridad y claves | 20% | 5 | 3 | 5 |
| Recuperacion | 20% | 2 | 5 | 5 |
| Costos | 15% | 2 | 4 | 3 |
| Latencia | 10% | 5 | 3 | 4 |
| Escalabilidad | 10% | 2 | 5 | 4 |
| Total ponderado | 100% | 3.65 | 3.50 | 4.25 |

Las puntuaciones son estimaciones arquitectonicas.
No corresponden a cotizaciones ni mediciones productivas.

## 5. Decision

Se propone una arquitectura hibrida para produccion.

Los datos operativos sensibles y la custodia principal
de claves permaneceran preferentemente en Ecuador.

Los respaldos externos podran almacenarse en regiones
autorizadas, previa evaluacion juridica, contractual,
tecnica y de riesgos.

El cifrado no elimina por si solo las obligaciones
relacionadas con transferencias internacionales.

## 6. Cumplimiento normativo

La organizacion debera evaluar la aplicacion de:

- Ley Organica de Proteccion de Datos Personales.
- Reglamento General de la LOPDP.
- Disposiciones de la autoridad de proteccion de datos.
- Obligaciones tributarias y documentales aplicables.

Se deberan documentar:

- Finalidad y base legitimadora del tratamiento.
- Responsables y encargados del tratamiento.
- Ubicacion y destinatarios de los datos.
- Garantias aplicables a transferencias internacionales.
- Medidas de seguridad y gestion de incidentes.
- Retencion y eliminacion de informacion.
- Procedimientos para ejercer derechos de los titulares.

No se presupone una obligacion general de almacenar
todos los datos exclusivamente dentro de Ecuador.

La aplicacion normativa y los plazos legales concretos
deberan ser confirmados antes del despliegue productivo.

## 7. Custodia y jerarquia de claves

Vault:

- Almacenamiento persistente de claves.
- Control de acceso y procedimiento de unseal.

KES:

- Gestion de claves utilizadas por MinIO.
- Autenticacion mediante TLS mutuo.

MinIO:

- Cifrado SSE-KMS.
- Separacion de claves por dominio.
- Claves de datos individuales protegidas por el KMS.

Claves implementadas:

- clave-minio-interna
- clave-respaldos
- clave-documentos
- clave-documentos-2
- clave-evidencias

pgBackRest incorpora adicionalmente cifrado AES-256-CBC.

Las claves antiguas no se eliminaran mientras existan
objetos o versiones que dependan de ellas.

La recuperacion externa requiere disponibilidad segura
de las claves y de sus procedimientos de recuperacion.

## 8. Evidencia experimental

El laboratorio demostro:

- Cuatro nodos MinIO distribuidos.
- Cuatro unidades de almacenamiento de 10 GiB.
- Erasure Coding EC:2.
- Comunicaciones TLS.
- Continuidad de lectura y escritura ante un nodo caido.
- Rotacion de clave de documentos.
- Migracion de 1431 objetos originales.
- Integridad SHA256 de 1431 objetos.
- Conservacion de versiones originales evaluadas.
- Validacion SSE-KMS de 2601 objetos nuevos.
- Total de 4032 objetos evaluados.
- Diez pruebas negativas IAM satisfactorias.
- Dos restauraciones PostgreSQL.
- Recuperacion de 100 registros y un registro de control.
- Coincidencia SHA256 de las tablas evaluadas.

Las seis observaciones IAM iniciales fueron falsos
negativos del clasificador de mensajes de error.

Se conservaron las evidencias originales y corregidas.

## 9. Riesgos residuales

- Vault y KES constituyen puntos unicos de fallo
  en el laboratorio.
- La arquitectura hibrida productiva no fue desplegada.
- La disponibilidad de claves es indispensable para DR.
- La proteccion IAM no equivale a inmutabilidad WORM.
- No se verificaron todas las versiones historicas.
- La residencia de datos productivos requiere
  aprobacion organizacional y juridica.

## 10. Consecuencias y seguimiento

- Mantener un inventario de datos actualizado.
- Revisar accesos y politicas periodicamente.
- Probar restauraciones y recuperacion de claves.
- Implementar redundancia del KMS en produccion.
- Definir mecanismos autorizados de transferencia.
- Revisar costos, latencia y objetivos RTO/RPO.
- Establecer procedimientos de retencion y eliminacion.

## 11. Referencias

- Ley Organica de Proteccion de Datos Personales,
  Ecuador.
- Reglamento General de la LOPDP.
- Documentacion oficial de MinIO.
- Documentacion oficial de HashiCorp Vault.
- Documentacion oficial de KES.
- Documentacion oficial de pgBackRest.

Las referencias legales requieren verificacion de
vigencia y aplicabilidad antes de produccion.

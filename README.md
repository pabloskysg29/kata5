
# Kata 5 – Balanceo de carga dinámico con NGINX y Consul

## Descripción

Quinta kata de la asignatura Ingeniería del Software II de la Universidad de Las Palmas de Gran Canaria.

El objetivo de esta práctica es implementar un sistema de balanceo de carga dinámico para un servicio web que calcula la sucesión de Fibonacci, utilizando NGINX como balanceador y Consul como mecanismo de descubrimiento de servicios.

## Tecnologías utilizadas

- Java 27
- Maven
- Javalin
- Gson
- Docker y Docker Compose
- NGINX
- HashiCorp Consul
- Bash
- Git y GitHub

## Funcionalidades

- Despliegue de múltiples réplicas de un mismo servicio.
- Gestión independiente de dos versiones de la API.
- Registro y descubrimiento de servicios mediante Consul.
- Comprobación del estado de las instancias.
- Distribución de peticiones mediante NGINX.
- Incorporación y retirada dinámica de réplicas sin reiniciar NGINX.
- Automatización de las pruebas de funcionamiento.

## Estructura del proyecto

- `src/`: implementación del servicio Fibonacci.
- `load-balancer/`: configuración de NGINX y Docker Compose.
- `scripts/`: scripts de comprobación y automatización.
- `evidence/`: resultados de los cuatro experimentos realizados.
- `pom.xml`: configuración de Maven.

## Ejecución

Con Docker Desktop iniciado, compilar el proyecto:

```bash
mvn clean package
```

Ejecutar el experimento en modo manual:

```bash
bash scripts/trial.sh intento-1 manual
```

El script se encarga de iniciar la infraestructura, ejecutar las instancias del servicio y realizar las comprobaciones correspondientes.

## Endpoints

Durante la ejecución del experimento:

- Versión 1: http://localhost:8080/api/v1/fibonacci/?n=10
- Versión 2: http://localhost:8080/api/v2/fibonacci/?n=10
- Interfaz de Consul: http://localhost:8500

## Experimentos realizados

Se han realizado cuatro experimentos, cada uno dividido en tres fases:

1. Despliegue inicial de cuatro réplicas.
2. Retirada de una réplica de la versión 1.
3. Incorporación de una nueva réplica.

En los cuatro experimentos se ha comprobado el funcionamiento del balanceo de carga, la validez de las respuestas y la ausencia de reinicios de NGINX durante las pruebas.

Los resultados se encuentran disponibles en el directorio `evidence/`.

## Vídeo explicativo

https://youtu.be/27VUhn1OSRM

## Autor

Pablo Santana González

Universidad de Las Palmas de Gran Canaria

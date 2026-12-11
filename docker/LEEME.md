# EventoITCH con Docker

## Qué es Docker (en corto)

Docker empaqueta un programa junto con todo lo que necesita para correr (Java, librerías, configuración) en una **imagen**. Esa imagen se ejecuta como un **contenedor** y funciona igual en cualquier computadora o servidor que tenga Docker, sin instalar Java ni MySQL a mano.

- **Dockerfile**: la receta para construir la imagen de un programa.
- **Imagen**: el resultado de la receta (como un instalador ya armado).
- **Contenedor**: la imagen en ejecución.
- **Volumen**: una carpeta que vive fuera del contenedor, para que los datos (BD, fotos) no se pierdan.
- **Docker Compose**: un archivo (`docker-compose.yml`) que levanta varios contenedores juntos.

## Cómo quedó EventoITCH

| Contenedor | Qué es | Puerto |
|---|---|---|
| `eventoitch-mysql` | MySQL 8.4 con la base `tspproyecto` | 3307 (afuera) → 3306 |
| `eventoitch-clima` | Microservicio de clima (`clima-servicio`) | 8082 |
| `eventoitch-app` | El sistema EventoITCH | 8080 |

Archivos:

- `Dockerfile` (raíz): construye EventoITCH en dos etapas (compila con Maven y después solo deja Java + el .jar).
- `clima-servicio/Dockerfile`: lo mismo para el microservicio.
- `docker-compose.yml`: une los tres contenedores.
- `docker/mysql/tspproyecto.sql`: respaldo de la BD (1/12/2026). MySQL lo ejecuta solo la primera vez.
- `docker/imagenes/`: fotos de espacios y usuarios; aquí también se guardan los PDF de constancias.

No se modificó el código Java. Spring Boot deja reemplazar valores de `application.properties` con variables de entorno, y el `docker-compose.yml` las usa para cambiar las rutas `C:/Users/...` por carpetas del contenedor, la dirección del clima y la zona horaria de México.

## Instalar Docker en Windows

1. Instalar WSL (abrir PowerShell **como administrador**): `wsl --install` y reiniciar.
2. Descargar Docker Desktop de https://www.docker.com/products/docker-desktop/ e instalarlo.
3. Abrir Docker Desktop y esperar a que diga *Engine running*.
4. Comprobar en una terminal: `docker --version` y `docker compose version`.

## Comandos

Desde la carpeta `EventoITCH`:

```powershell
docker compose up -d --build      # construye las imágenes y levanta todo
docker compose ps                 # ver qué contenedores están corriendo
docker compose logs -f app        # ver el log de EventoITCH
docker compose down               # apagar (los datos se quedan)
docker compose down -v            # apagar y BORRAR la BD del contenedor (vuelve a cargar el respaldo al subir)
```

Luego entrar a http://localhost:8080 con las cuentas de `respaldo/usuarios_prueba.txt`.

Para que los QR funcionen desde el celular, antes de levantar se cambia la dirección:

```powershell
$env:URL_BASE = "http://192.168.X.X:8080"; docker compose up -d
```

## Hosting

Como el proyecto ya está en Docker Compose, la forma más sencilla de subirlo es **una máquina virtual Linux** en la nube: se instala Docker, se copia el proyecto y se corre el mismo `docker compose up -d --build`. Se abre el puerto 8080 y se pone `URL_BASE=http://IP-PUBLICA:8080`.

| Opción | Lo gratis | ¿Pide tarjeta? | Comentario |
|---|---|---|---|
| **Azure for Students** | Crédito de $100 USD por 12 meses, renovable mientras seas estudiante | No (con correo institucional) | La más fácil para estudiantes. VM Linux B1ms/B2s + Docker Compose |
| **AWS Free Tier** | Hasta $200 USD en créditos, plan gratuito de 6 meses | Normalmente sí | EC2 + Docker Compose. Muy pedido en el trabajo |
| **Google Cloud** | $300 USD por 90 días | Sí | Compute Engine (VM) o Cloud Run. La prueba se acaba a los 90 días |
| **Oracle Cloud Always Free** | VM ARM de hasta 4 núcleos y 24 GB de RAM, sin fecha de vencimiento | Sí (verificación) | La más potente gratis, pero a veces no hay capacidad para crear la VM |
| Render / Railway | Planes chicos o de prueba | Varía | Más sencillos, pero sin MySQL gratis o con límites; habría que adaptar más |

**Recomendación:** Azure for Students con una VM Linux y Docker Compose. No pide tarjeta, el crédito dura un año y se usa exactamente el mismo `docker-compose.yml` que en la computadora.

Los precios y créditos cambian seguido; revisar la página oficial antes de registrarse:

- https://azure.microsoft.com/free/students/
- https://aws.amazon.com/free/
- https://cloud.google.com/free
- https://docs.oracle.com/iaas/Content/FreeTier/resourceref.htm

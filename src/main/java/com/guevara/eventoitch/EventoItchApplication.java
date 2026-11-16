package com.guevara.eventoitch;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

// Clase principal: desde aqui arranca todo el sistema.
// @SpringBootApplication activa la configuracion automatica y busca los
// controladores, servicios y repositorios dentro de este paquete
@SpringBootApplication
public class EventoItchApplication {

    // Levanta la aplicacion con Tomcat en el puerto 8080
    public static void main(String[] args) {
        SpringApplication.run(EventoItchApplication.class, args);
    }

    //hola como estan todos

    //otro comentario con una historia de terror jajajaja
}

package com.guevara.eventoitch;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;

// Prueba basica: revisa que toda la aplicacion arranque
// (controladores, servicios, repositorios y la conexion a MySQL) sin errores
@SpringBootTest
class EventoItchApplicationTests {

    // Si el contexto de Spring no carga, esta prueba falla
    @Test
    void contextLoads() {
    }

}

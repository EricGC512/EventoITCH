package com.guevara.eventoitch.security;

import javax.sql.DataSource;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.provisioning.JdbcUserDetailsManager;
import org.springframework.security.provisioning.UserDetailsManager;
import org.springframework.security.web.SecurityFilterChain;

// Igual que en EmpleosMVC: Spring Security revisa los usuarios en la base de datos.
// La diferencia es que aqui las credenciales estan en la tabla "autenticacion" (modulo 2)
// y el rol es el tipo de usuario (tabla "tipousuario")

//anotación para indicar que es una configuración
@Configuration

//anotación para indicar que se utiliza la seguridad web de Spring Security
@EnableWebSecurity
public class DatabaseWebSecurity {

    // Nombres de los roles (son los nombres de la tabla tipousuario)
    private static final String ESTUDIANTE = "ESTUDIANTE";
    private static final String DOCENTE = "DOCENTE";
    private static final String INVITADO = "INVITADO";
    private static final String ORGANIZADOR = "ORGANIZADOR";
    private static final String ADMINISTRADOR = "ADMINISTRADOR";

    @Bean
    UserDetailsManager usuarios(DataSource dataSource) {
        JdbcUserDetailsManager users = new JdbcUserDetailsManager(dataSource);
        // 1) username, contraseña cifrada y si esta activo (estatus 1 = puede entrar, 0 = bloqueado)
        users.setUsersByUsernameQuery("select a.username, a.passwordHash, u.estatus from autenticacion a "
                + "inner join usuario u on u.id = a.idUsuario where a.username = ?");
        // 2) su rol: el nombre del tipo de usuario (ESTUDIANTE, DOCENTE, ...)
        users.setAuthoritiesByUsernameQuery("select a.username, t.nombre from autenticacion a "
                + "inner join tipousuario t on t.id = a.idRol where a.username = ?");
        return users;
    }

    // las contraseñas se guardan cifradas con BCrypt; Spring Security usa este bean
    // para cifrar al registrar y para comparar al iniciar sesión
    @Bean
    PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public SecurityFilterChain filtrosUsuarios(HttpSecurity http) throws Exception {

        // Las reglas se revisan de ARRIBA hacia ABAJO: la primera que coincide con la URL es la que se aplica.
        // Por eso las rutas especificas van antes que las generales (por ejemplo /asistencia/validar/** antes que /asistencia/**)
        http.authorizeHttpRequests(auth -> auth

                // Sin iniciar sesion: la pagina de inicio (eventos presentes y futuros), ingresar, registrarse,
                // el estilo de la plantilla, las imagenes, los archivos JavaScript (Chart.js para las graficas)
                // y la pagina de error ("No tienes acceso")
                .requestMatchers("/", "/login", "/registro", "/guardarregistro",
                        "/adminlte/**", "/images/**", "/logos/**", "/js/**", "/error").permitAll()

                // ===================== MODULO 1: USUARIOS (solo administrador) =====================
                .requestMatchers("/usuario/**").hasAuthority(ADMINISTRADOR)

                // Categorias y espacios: solo administrador
                .requestMatchers("/categoria/**", "/espacio/**").hasAuthority(ADMINISTRADOR)

                // ===================== SOLICITUDES PARA SER ORGANIZADOR =====================
                // Las manda un estudiante o un docente; las revisa solo el administrador
                .requestMatchers("/solicitudorganizador/solicitar", "/solicitudorganizador/guardar")
                        .hasAnyAuthority(ESTUDIANTE, DOCENTE)
                .requestMatchers("/solicitudorganizador/**").hasAuthority(ADMINISTRADOR)

                // ===================== MI CUENTA (puntos 1, 3, 4 y 6) =====================
                // Mis asistencias (punto 4): el invitado no tiene este punto
                .requestMatchers("/mi/asistencias").hasAnyAuthority(ESTUDIANTE, DOCENTE, ORGANIZADOR, ADMINISTRADOR)
                // Inscribirse o solicitar inscripcion, mis inscripciones, mis QR y mis constancias.
                // (al docente sin inscripciones, el controlador le muestra "No tienes acceso" en QR y constancias)
                .requestMatchers("/mi/**").hasAnyAuthority(ESTUDIANTE, DOCENTE, INVITADO, ORGANIZADOR)

                // ===================== ASISTENCIA =====================
                // Escanear el QR del evento con su propio celular (opcion B): cualquier participante
                .requestMatchers("/asistencia/registrarme/**").hasAnyAuthority(ESTUDIANTE, DOCENTE, INVITADO, ORGANIZADOR)
                // Buscar estudiantes (punto 4 del docente)
                .requestMatchers("/asistencia/estudiantes").hasAnyAuthority(DOCENTE, ORGANIZADOR, ADMINISTRADOR)
                // Historial de asistencias de una persona. El estudiante solo ve el suyo y el docente
                // el suyo y el de los estudiantes (lo revisa el controlador)
                .requestMatchers("/asistencia/historial/**").hasAnyAuthority(ESTUDIANTE, DOCENTE, ORGANIZADOR, ADMINISTRADOR)
                // Cambiar o eliminar una asistencia y registrar dias pasados: solo administrador
                .requestMatchers("/asistencia/cambiarasistio", "/asistencia/eliminarasistencia",
                        "/asistencia/registrardiapasado").hasAuthority(ADMINISTRADOR)
                // Lo demas de asistencia (escanear QR personales, registro rapido, pase de lista)
                .requestMatchers("/asistencia/**").hasAnyAuthority(ORGANIZADOR, ADMINISTRADOR)

                // ===================== QR Y CONSTANCIAS =====================
                // QR del evento para proyectarlo: organizador y administrador
                .requestMatchers("/qr/evento/**").hasAnyAuthority(ORGANIZADOR, ADMINISTRADOR)
                // QR personales, vista previa y descarga de la constancia: con sesion iniciada.
                // El controlador revisa que sean SUYOS (o que sea el organizador del evento o el administrador)
                .requestMatchers("/qr/**", "/constancia/vistapreviaconstancia/**",
                        "/constancia/descargarconstancia/**").authenticated()

                // ===================== CLIMA =====================
                // Las alertas de clima las pueden ver todos los que iniciaron sesion
                .requestMatchers("/clima/listarclima").authenticated()
                // Consultar el clima y decidir que hacer con un evento en riesgo
                .requestMatchers("/clima/**").hasAnyAuthority(ORGANIZADOR, ADMINISTRADOR)

                // ===================== NOTIFICACIONES (punto 5) =====================
                // Cada quien ve las suyas; el administrador ve todas (lo revisa el controlador)
                .requestMatchers("/notificacion/**").authenticated()

                // ===================== MODULOS DEL ORGANIZADOR =====================
                // Eventos, agenda, inscripciones (y sus solicitudes), participantes, constancias y reportes.
                // El organizador solo ve SUS eventos (lo revisa cada controlador)
                .requestMatchers("/evento/**", "/agenda/**", "/inscripcion/**", "/participante/**",
                        "/constancia/**", "/reporte/**").hasAnyAuthority(ORGANIZADOR, ADMINISTRADOR)

                // Todas las demás URLs: solo el administrador
                .anyRequest().hasAuthority(ADMINISTRADOR))

                // Página de login propia (plantilla AdminLTE); no requiere autenticación.
                // Al entrar va al inicio, o a la pagina que queria abrir antes de que le pidieran iniciar sesion
                // (por ejemplo, el QR del evento que escaneo con el celular)
                .formLogin(form -> form.loginPage("/login").defaultSuccessUrl("/", false).permitAll());

        // Vista previa de los PDF: Spring Security no deja mostrar las paginas del sistema dentro de un iframe
        // (proteccion contra "clickjacking"). sameOrigin lo permite solo si el iframe esta en una pagina
        // del mismo sistema, que es lo que hace la vista previa
        http.headers(headers -> headers.frameOptions(frame -> frame.sameOrigin()));

        return http.build();
    }
}

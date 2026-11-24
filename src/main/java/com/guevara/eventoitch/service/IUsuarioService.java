package com.guevara.eventoitch.service;

import com.guevara.eventoitch.model.Autenticacion;
import com.guevara.eventoitch.model.TipoUsuario;
import com.guevara.eventoitch.model.Usuario;

import java.util.List;

// Modulos 1 y 2: usuarios, sus tipos y su cuenta de acceso (autenticacion)
public interface IUsuarioService {

    // ===================== CONSULTAS =====================

    // Todos los usuarios (activos e inactivos), por nombre. Para el CRUD del administrador
    List<Usuario> buscarTodos();

    // Buscador del CRUD: nombre, apellidos o numero de control / RFC contiene el texto (activos e inactivos)
    List<Usuario> buscarUsuarios(String texto);

    // Usuarios de tipo ORGANIZADOR que esten activos
    List<Usuario> buscarOrganizadores();

    // Usuarios activos de cierto tipo (por ejemplo, todos los ADMINISTRADOR para avisarles algo)
    List<Usuario> buscarActivosPorTipo(String nombreTipo);

    // Participantes que se pueden inscribir: ESTUDIANTE, DOCENTE e INVITADO activos
    List<Usuario> buscarParticipantes();

    // Buscador: participantes activos cuyo nombre, apellidos o numero de control contienen el texto
    List<Usuario> buscarParticipantes(String texto);

    // Solo ESTUDIANTES activos que coinciden con el texto (para que el docente busque asistencias)
    List<Usuario> buscarEstudiantes(String texto);

    // Un usuario por su id (o null si no existe)
    Usuario buscarUsuarioPorId(Integer id);

    // El usuario que inicio sesion, por su username (o null)
    Usuario buscarPorUsername(String username);

    // La cuenta de acceso de un usuario (o null)
    Autenticacion buscarAutenticacion(Integer idUsuario);

    // Los 5 tipos de usuario (para el <select> del formulario)
    List<TipoUsuario> buscarTiposUsuario();

    TipoUsuario buscarTipoPorNombre(String nombre);

    // true si se puede inscribir a eventos: activo y de tipo ESTUDIANTE, DOCENTE, INVITADO u ORGANIZADOR
    // (el organizador solo en eventos que NO organiza; eso lo revisa el servicio de inscripciones)
    boolean puedeInscribirse(Usuario usuario);

    // ===================== GUARDAR =====================

    // Guarda un usuario nuevo o editado y su cuenta de acceso (username = numero de control o RFC).
    // "password" es la contraseña SIN cifrar: aqui se cifra con BCrypt. Al editar puede venir vacia (no se cambia).
    // Si el numero de control ya existia pero el usuario estaba dado de baja (estatus 0), se REACTIVA.
    // Regresa null si todo bien, o el texto del error
    String guardarUsuario(Usuario usuario, String password);

    // Borrado logico: estatus 0 (ya no puede iniciar sesion ni aparece en las listas)
    void eliminarUsuario(Integer id);

    // Lo vuelve a activar (estatus 1)
    void activarUsuario(Integer id);

    // Cambia el tipo de usuario (y el rol de su cuenta). Por ejemplo, de ESTUDIANTE a ORGANIZADOR
    void cambiarTipo(Usuario usuario, String nombreTipo);

    // Guarda la fecha y hora de su ultimo acceso al sistema
    void registrarAcceso(Usuario usuario);
}

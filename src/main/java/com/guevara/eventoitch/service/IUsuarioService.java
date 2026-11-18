package com.guevara.eventoitch.service;

import com.guevara.eventoitch.model.Usuario;

import java.util.List;

// Solo LEE usuarios: organizadores para los eventos y participantes para las inscripciones.
// El CRUD completo de Usuarios es el modulo 1 (todavia no toca)
public interface IUsuarioService {

    // Usuarios de tipo ORGANIZADOR que esten activos
    List<Usuario> buscarOrganizadores();

    // Usuarios que se pueden inscribir a un evento: ESTUDIANTE, DOCENTE e INVITADO activos
    List<Usuario> buscarParticipantes();

    // Buscador: participantes activos cuyo nombre, apellidos o numero de control contienen el texto
    List<Usuario> buscarParticipantes(String texto);

    // Un usuario por su id (o null si no existe)
    Usuario buscarUsuarioPorId(Integer id);

    // true si el usuario es de un tipo que se puede inscribir (ESTUDIANTE, DOCENTE o INVITADO)
    boolean puedeInscribirse(Usuario usuario);
}

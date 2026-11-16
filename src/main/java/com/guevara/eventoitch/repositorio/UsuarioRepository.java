package com.guevara.eventoitch.repositorio;

import com.guevara.eventoitch.model.TipoUsuario;
import com.guevara.eventoitch.model.Usuario;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface UsuarioRepository extends JpaRepository<Usuario, Integer> {

    // SELECT * FROM usuario WHERE tipoUsuario = ? AND estatus = ?
    // Para llenar el select de organizadores en el formulario de Eventos
    List<Usuario> findByTipoUsuarioAndEstatus(TipoUsuario tipoUsuario, Integer estatus);

    // SELECT * FROM usuario WHERE tipoUsuario IN (...) AND estatus = ? ORDER BY nombre
    // Para la lista de participantes (estudiantes, docentes e invitados activos)
    List<Usuario> findByTipoUsuarioInAndEstatusOrderByNombreAsc(List<TipoUsuario> tipos, Integer estatus);

    // Busqueda de participantes por nombre (WHERE nombre LIKE '%texto%')
    List<Usuario> findByTipoUsuarioInAndEstatusAndNombreContaining(List<TipoUsuario> tipos, Integer estatus,
                                                                   String nombre);
}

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

    // Buscador de participantes: el texto se busca en el nombre, en los apellidos O en el numero de control
    // WHERE nombre LIKE '%texto%' OR apellidos LIKE '%texto%' OR numeroControl LIKE '%texto%' ORDER BY nombre
    // (se manda el MISMO texto en los tres parametros; el servicio despues deja solo a los participantes activos)
    List<Usuario> findByNombreContainingOrApellidosContainingOrNumeroControlContainingOrderByNombreAsc(
            String nombre, String apellidos, String numeroControl);
}

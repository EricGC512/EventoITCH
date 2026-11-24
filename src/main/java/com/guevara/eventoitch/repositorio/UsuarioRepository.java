package com.guevara.eventoitch.repositorio;

import com.guevara.eventoitch.model.Usuario;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface UsuarioRepository extends JpaRepository<Usuario, Integer> {

    // "TipoUsuarioNombre" = entra al atributo tipoUsuario y de ahi a su nombre (JOIN con tipousuario)
    // SELECT * FROM usuario u JOIN tipousuario t ON u.idTipoUsuario = t.id WHERE t.nombre = ? AND u.estatus = ?
    // Para llenar el select de organizadores en el formulario de Eventos
    List<Usuario> findByTipoUsuarioNombreAndEstatus(String nombreTipo, Integer estatus);

    // ... WHERE t.nombre IN (...) AND u.estatus = ? ORDER BY nombre
    // Para la lista de participantes (estudiantes, docentes e invitados activos)
    List<Usuario> findByTipoUsuarioNombreInAndEstatusOrderByNombreAsc(List<String> nombresTipo, Integer estatus);

    // SELECT * FROM usuario WHERE numeroControl = ?  (para no repetir numeros de control y para reactivar)
    Usuario findByNumeroControl(String numeroControl);

    // Buscador de participantes: el texto se busca en el nombre, en los apellidos O en el numero de control
    // WHERE nombre LIKE '%texto%' OR apellidos LIKE '%texto%' OR numeroControl LIKE '%texto%' ORDER BY nombre
    // (se manda el MISMO texto en los tres parametros; el servicio despues deja solo a los participantes activos)
    List<Usuario> findByNombreContainingOrApellidosContainingOrNumeroControlContainingOrderByNombreAsc(
            String nombre, String apellidos, String numeroControl);
}

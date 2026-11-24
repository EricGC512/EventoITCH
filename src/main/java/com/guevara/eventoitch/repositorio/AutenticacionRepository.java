package com.guevara.eventoitch.repositorio;

import com.guevara.eventoitch.model.Autenticacion;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AutenticacionRepository extends JpaRepository<Autenticacion, Integer> {

    // SELECT * FROM autenticacion WHERE username = ?
    // (para saber quien inicio sesion y para no repetir usernames)
    Autenticacion findByUsername(String username);

    // La cuenta de acceso de un usuario: SELECT * FROM autenticacion WHERE idUsuario = ?
    Autenticacion findByUsuarioId(Integer idUsuario);
}

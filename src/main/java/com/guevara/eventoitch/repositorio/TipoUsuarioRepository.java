package com.guevara.eventoitch.repositorio;

import com.guevara.eventoitch.model.TipoUsuario;
import org.springframework.data.jpa.repository.JpaRepository;

public interface TipoUsuarioRepository extends JpaRepository<TipoUsuario, Integer> {

    // SELECT * FROM tipousuario WHERE nombre = ?   (por ejemplo "ESTUDIANTE")
    TipoUsuario findByNombre(String nombre);
}

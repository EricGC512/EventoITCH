package com.guevara.eventoitch.repositorio;

import com.guevara.eventoitch.model.Reporte;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ReporteRepository extends JpaRepository<Reporte, Integer> {

    // Reportes que genero un usuario, los mas nuevos primero (lo que ve el organizador)
    List<Reporte> findByUsuarioIdOrderByFechaGeneracionDesc(Integer idUsuario);
}

package com.guevara.eventoitch.repositorio;

import com.guevara.eventoitch.model.ReporteDetalle;
import org.springframework.data.jpa.repository.JpaRepository;

// Renglones de los reportes guardados. Solo se usa save() de JpaRepository:
// los renglones de un reporte se leen con reporte.getDetalles() (relacion One to Many)
public interface ReporteDetalleRepository extends JpaRepository<ReporteDetalle, Integer> {
}

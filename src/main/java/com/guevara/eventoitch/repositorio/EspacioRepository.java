package com.guevara.eventoitch.repositorio;

import com.guevara.eventoitch.model.EstadoEspacio;
import com.guevara.eventoitch.model.Espacio;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

// Mismo esquema que CategoriaRepository: los metodos derivados arman el SQL solos
public interface EspacioRepository extends JpaRepository<Espacio, Integer> {

    // SELECT * FROM espacio WHERE estatus = ?  (con 1 = espacios activos)
    List<Espacio> findByEstatus(Integer estatus);

    // SELECT * FROM espacio WHERE nombre = ?  (para no repetir nombres y para reactivar)
    Espacio findByNombre(String nombre);

    // SELECT * FROM espacio WHERE id = ? AND estatus = ?  (solo si esta activo)
    Espacio findByIdAndEstatus(Integer id, Integer estatus);

    // Para el formulario de Eventos: activos Y disponibles
    // SELECT * FROM espacio WHERE estatus = ? AND estado = ?
    List<Espacio> findByEstatusAndEstado(Integer estatus, EstadoEspacio estado);

    // BUSQUEDA: SELECT * FROM espacio WHERE nombre LIKE '%texto%' AND estatus = ?
    List<Espacio> findByNombreContainingAndEstatus(String nombre, Integer estatus);
}

package com.guevara.eventoitch.repositorio;

import com.guevara.eventoitch.model.EstadoEspacio;
import com.guevara.eventoitch.model.Espacio;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

// Mismo esquema que CategoriaRepository: los metodos derivados arman el SQL solos
public interface EspacioRepository extends JpaRepository<Espacio, Integer> {

    // Espacios con cierto estatus (con 1 = espacios activos)
    List<Espacio> findByEstatus(Integer estatus);

    // El espacio con ese nombre (para no repetir nombres y para reactivar)
    Espacio findByNombre(String nombre);

    // Busqueda por ID (solo si esta activo)
    Espacio findByIdAndEstatus(Integer id, Integer estatus);

    // Para el formulario de Eventos: activos Y disponibles
    List<Espacio> findByEstatusAndEstado(Integer estatus, EstadoEspacio estado);

    // BUSQUEDA: los espacios activos cuyo nombre contiene el texto
    List<Espacio> findByNombreContainingAndEstatus(String nombre, Integer estatus);
}

package com.guevara.eventoitch.repositorio;

import com.guevara.eventoitch.model.Categoria;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

// Al extender JpaRepository ya tengo save, findById, findAll y deleteById sin escribirlos.
// Los demas metodos son "derivados": Spring arma el SQL leyendo el nombre del metodo
public interface CategoriaRepository extends JpaRepository<Categoria, Integer> {

    // SELECT * FROM categoria WHERE estatus = ?
    // Con estatus 1 me da la lista de categorias activas
    List<Categoria> findByEstatus(Integer estatus);

    // SELECT * FROM categoria WHERE nombre = ?
    // Lo uso para no repetir nombres y para reactivar una categoria eliminada
    Categoria findByNombre(String nombre);

    // ===================== BUSQUEDAS =====================

    // SELECT * FROM categoria WHERE id = ? AND estatus = ?
    // Busqueda por ID (solo si esta activa)
    Categoria findByIdAndEstatus(Integer id, Integer estatus);

    // SELECT * FROM categoria WHERE nombre LIKE '%texto%' AND estatus = ?
    // "Containing" hace que Spring genere el LIKE de MySQL y le ponga los % solo
    List<Categoria> findByNombreContainingAndEstatus(String nombre, Integer estatus);
}

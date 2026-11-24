package com.guevara.eventoitch.repositorio;

import com.guevara.eventoitch.model.Evento;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface EventoRepository extends JpaRepository<Evento, Integer> {

    // ===================== BUSQUEDAS =====================
    // (la busqueda por ID usa findById, que ya viene en JpaRepository)

    // BUSQUEDA POR NOMBRE
    // SELECT * FROM evento WHERE titulo LIKE '%texto%'
    List<Evento> findByTituloContaining(String titulo);

    // BUSQUEDA POR LUGAR
    // "EspacioNombre" = entra al atributo espacio y de ahi a su nombre (evento.espacio.nombre)
    // SELECT * FROM evento e JOIN espacio s ON e.idEspacio = s.id WHERE s.nombre LIKE '%texto%'
    List<Evento> findByEspacioNombreContaining(String nombreEspacio);

    // ===================== METODOS DE APOYO =====================

    // Eventos de una categoria: SELECT * FROM evento WHERE idCategoria = ?
    // (para no eliminar una categoria que todavia usa algun evento)
    List<Evento> findByCategoriaId(Integer idCategoria);

    // Eventos de un organizador: SELECT * FROM evento WHERE idOrganizador = ?
    // (el organizador solo ve y maneja SUS eventos)
    List<Evento> findByOrganizadorId(Integer idOrganizador);

    // Eventos de un espacio: SELECT * FROM evento WHERE idEspacio = ?
    // (para no eliminar un espacio en uso y para revisar su capacidad al editarlo)
    List<Evento> findByEspacioId(Integer idEspacio);
}

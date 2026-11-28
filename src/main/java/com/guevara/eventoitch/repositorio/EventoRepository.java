package com.guevara.eventoitch.repositorio;

import com.guevara.eventoitch.model.Evento;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface EventoRepository extends JpaRepository<Evento, Integer> {

    // ===================== BUSQUEDAS =====================
    // (la busqueda por ID usa findById, que ya viene en JpaRepository)

    // BUSQUEDA POR NOMBRE
    // Los eventos cuyo titulo contiene el texto
    List<Evento> findByTituloContaining(String titulo);

    // BUSQUEDA POR LUGAR
    // "EspacioNombre" = entra al atributo espacio y de ahi a su nombre (evento.espacio.nombre)
    List<Evento> findByEspacioNombreContaining(String nombreEspacio);

    // ===================== METODOS DE APOYO =====================

    // Eventos de una categoria (por el id de la categoria)
    // (para no eliminar una categoria que todavia usa algun evento)
    List<Evento> findByCategoriaId(Integer idCategoria);

    // Eventos de un organizador (por el id del organizador)
    // (el organizador solo ve y maneja SUS eventos)
    List<Evento> findByOrganizadorId(Integer idOrganizador);

    // Eventos de un espacio (por el id del espacio)
    // (para no eliminar un espacio en uso y para revisar su capacidad al editarlo)
    List<Evento> findByEspacioId(Integer idEspacio);
}

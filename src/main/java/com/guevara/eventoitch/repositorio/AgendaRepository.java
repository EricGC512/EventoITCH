package com.guevara.eventoitch.repositorio;

import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.EstadoDisponibilidad;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

public interface AgendaRepository extends JpaRepository<Agenda, Integer> {

    // ===================== BUSQUEDAS DE LA AGENDA =====================

    // 1) y 2) Fecha especifica y rango de fechas.
    //    Un evento aparece si alguno de sus dias cae en lo que se busco:
    //    WHERE fechaInicio <= ? AND fechaFin >= ?
    //    - Fecha especifica: se manda la MISMA fecha en los dos parametros
    //      (buscar el 11 de diciembre encuentra el evento del 10 al 13)
    //    - Rango: se manda (hasta, desde), asi salen los eventos que se enciman con el rango
    List<Agenda> findByFechaInicioLessThanEqualAndFechaFinGreaterThanEqual(LocalDate fecha1, LocalDate fecha2);

    // 3) Hora: horarios que estan ocurriendo a esa hora
    //    WHERE horaInicio <= ? AND horaFin > ?
    //    (se le manda la MISMA hora en los dos parametros)
    List<Agenda> findByHoraInicioLessThanEqualAndHoraFinGreaterThan(LocalTime hora1, LocalTime hora2);

    // 4) Rango de horas: horarios que EMPIEZAN entre dos horas
    //    WHERE horaInicio BETWEEN ? AND ?
    List<Agenda> findByHoraInicioBetween(LocalTime desde, LocalTime hasta);

    // 5) Nombre del evento:  JOIN evento ... WHERE evento.titulo LIKE '%texto%'
    List<Agenda> findByEventoTituloContaining(String titulo);

    // 6) Espacio:            JOIN espacio ... WHERE espacio.nombre LIKE '%texto%'
    List<Agenda> findByEspacioNombreContaining(String nombre);

    // ===================== METODOS DE APOYO =====================

    // Pagina de inicio: horarios que terminan hoy o despues, del mas proximo al mas lejano
    // WHERE fechaFin >= ? ORDER BY fechaInicio ASC, horaInicio ASC
    List<Agenda> findByFechaFinGreaterThanEqualOrderByFechaInicioAscHoraInicioAsc(LocalDate fecha);

    // El horario de un evento (para su detalle, inscripciones, QR y constancias).
    // Es una lista porque los registros viejos pueden tener mas de uno
    List<Agenda> findByEventoId(Integer idEvento);

    // ===================== TRASLAPE =====================
    // Busca horarios OCUPADOS del MISMO espacio que choquen con el horario nuevo.
    // Chocan si los dias se enciman Y las horas tambien:
    // WHERE idEspacio = ? AND estadoDisponibilidad = ?
    //   AND fechaInicio <= (fechaFin nueva) AND fechaFin >= (fechaInicio nueva)
    //   AND horaInicio < (horaFin nueva) AND horaFin > (horaInicio nueva)
    // (de 10 a 12 y de 12 a 14 NO chocan, porque uno termina justo cuando empieza el otro)
    List<Agenda> findByEspacioIdAndEstadoDisponibilidadAndFechaInicioLessThanEqualAndFechaFinGreaterThanEqualAndHoraInicioLessThanAndHoraFinGreaterThan(
            Integer idEspacio, EstadoDisponibilidad estado,
            LocalDate fechaFinNueva, LocalDate fechaInicioNueva,
            LocalTime horaFinNueva, LocalTime horaInicioNueva);
}

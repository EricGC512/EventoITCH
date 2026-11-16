package com.guevara.eventoitch.service.jpa;

import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.EstadoDisponibilidad;
import com.guevara.eventoitch.model.EstadoEspacio;
import com.guevara.eventoitch.model.EstadoEvento;
import com.guevara.eventoitch.model.Espacio;
import com.guevara.eventoitch.model.Evento;
import com.guevara.eventoitch.repositorio.AgendaRepository;
import com.guevara.eventoitch.service.IAgendaService;
import com.guevara.eventoitch.service.IEspacioService;
import com.guevara.eventoitch.service.IEventoService;
import com.guevara.eventoitch.util.Utileria;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.Optional;

@Service
public class AgendaServiceJPA implements IAgendaService {

    @Autowired
    private AgendaRepository repoAgenda;

    // Para traer el evento y el espacio completos al guardar un horario
    @Autowired
    private IEventoService eventoService;

    @Autowired
    private IEspacioService espacioService;

    @Override
    public List<Agenda> buscarTodasAgendas() {
        // findAll con Sort: ORDER BY fechaInicio ASC, horaInicio ASC
        return repoAgenda.findAll(Sort.by(Sort.Direction.ASC, "fechaInicio", "horaInicio"));
    }

    @Override
    public Agenda buscarAgendaPorId(Integer id) {
        Optional<Agenda> optional = repoAgenda.findById(id);
        if (optional.isPresent())
            return optional.get();
        return null;
    }

    @Override
    public List<Agenda> buscarAgendasPorEvento(Integer idEvento) {
        return repoAgenda.findByEventoId(idEvento);
    }

    @Override
    public Agenda buscarAgendaDeEvento(Integer idEvento) {
        // Cada evento tiene un solo horario; si no tiene ninguno regreso null
        List<Agenda> lista = repoAgenda.findByEventoId(idEvento);
        if (lista.isEmpty()) {
            return null;
        }
        return lista.get(0);
    }

    // ===================== BUSQUEDAS =====================

    @Override
    public List<Agenda> buscarPorFecha(LocalDate fecha) {
        // Misma fecha en los dos parametros: fechaInicio <= fecha AND fechaFin >= fecha
        // (asi sale un evento que esta en curso ese dia aunque haya empezado antes)
        return repoAgenda.findByFechaInicioLessThanEqualAndFechaFinGreaterThanEqual(fecha, fecha);
    }

    @Override
    public List<Agenda> buscarPorRangoFechas(LocalDate fechaInicio, LocalDate fechaFin) {
        // Eventos que tienen al menos un dia dentro del rango:
        // fechaInicio del evento <= fin del rango AND fechaFin del evento >= inicio del rango
        return repoAgenda.findByFechaInicioLessThanEqualAndFechaFinGreaterThanEqual(fechaFin, fechaInicio);
    }

    @Override
    public List<Agenda> buscarPorHora(LocalTime hora) {
        // Misma hora en los dos parametros: horaInicio <= hora AND horaFin > hora
        return repoAgenda.findByHoraInicioLessThanEqualAndHoraFinGreaterThan(hora, hora);
    }

    @Override
    public List<Agenda> buscarPorRangoHoras(LocalTime desde, LocalTime hasta) {
        return repoAgenda.findByHoraInicioBetween(desde, hasta);
    }

    @Override
    public List<Agenda> buscarPorNombreEvento(String titulo) {
        return repoAgenda.findByEventoTituloContaining(titulo.trim());
    }

    @Override
    public List<Agenda> buscarPorEspacio(String nombreEspacio) {
        return repoAgenda.findByEspacioNombreContaining(nombreEspacio.trim());
    }

    // ===================== GUARDAR CON VALIDACIONES =====================
    // Las reglas se revisan en orden; en cuanto una falla, regreso su mensaje
    // y el horario no se guarda

    @Override
    public String guardarAgenda(Agenda agenda) {

        // 1) Traer el EVENTO completo (del formulario solo llega su id)
        Evento evento = null;
        if (agenda.getEvento() != null && agenda.getEvento().getId() != null) {
            evento = eventoService.buscarEventoPorId(agenda.getEvento().getId());
        }
        if (evento == null) {
            return "Selecciona un evento valido";
        }

        // 1.1) Un evento CANCELADO o FINALIZADO ya no puede apartar (OCUPAR) el espacio
        if ((evento.getEstado() == EstadoEvento.CANCELADO || evento.getEstado() == EstadoEvento.FINALIZADO)
                && agenda.getEstadoDisponibilidad() == EstadoDisponibilidad.OCUPADO) {
            return "El evento " + evento.getTitulo() + " esta " + evento.getEstado()
                    + ": ya no puede ocupar el espacio";
        }

        // 2) El espacio NO se elige en la agenda: es el MISMO que tiene el evento.
        //    Traemos el espacio completo y validamos que este activo y DISPONIBLE
        Espacio espacio = null;
        if (evento.getEspacio() != null) {
            espacio = espacioService.buscarEspacioActivoPorId(evento.getEspacio().getId());
        }
        if (espacio == null || espacio.getEstado() != EstadoEspacio.DISPONIBLE) {
            return "El espacio del evento no esta disponible (esta eliminado o en MANTENIMIENTO). "
                    + "Cambia el espacio desde Eventos";
        }

        // 3) Cada evento tiene UN solo horario en la agenda.
        //    Si ya tiene uno (y no es este mismo que se esta editando), se edita ese
        for (Agenda otra : repoAgenda.findByEventoId(evento.getId())) {
            if (!otra.getId().equals(agenda.getId())) {
                return "El evento " + evento.getTitulo() + " ya tiene su horario en la agenda. "
                        + "Si quieres cambiarlo, edita ese horario";
            }
        }

        // 4) Fechas y horas obligatorias
        if (agenda.getFechaInicio() == null || agenda.getFechaFin() == null
                || agenda.getHoraInicio() == null || agenda.getHoraFin() == null) {
            return "La fecha de inicio, la fecha de fin, la hora de inicio y la hora de fin son obligatorias";
        }
        // 4.1) La fecha de fin no puede ser antes que la de inicio (si es un solo dia, son iguales)
        if (agenda.getFechaFin().isBefore(agenda.getFechaInicio())) {
            return "La fecha de fin debe ser igual o posterior a la fecha de inicio";
        }
        // 4.2) La hora de fin despues de la de inicio (es el horario de CADA dia)
        //      isAfter() es un metodo de LocalTime: "esta hora es DESPUES de esta otra?"
        if (!agenda.getHoraFin().isAfter(agenda.getHoraInicio())) {
            return "La hora de fin debe ser despues de la hora de inicio";
        }
        // 4.3) No se puede agendar empezando en una fecha que ya paso.
        //      LocalDate.now() = la fecha de hoy. isBefore() = "es ANTES de?"
        //      Al EDITAR un horario viejo se permite dejarle SU MISMA fecha de inicio (por ejemplo, para liberarlo),
        //      pero no cambiarla a otra fecha pasada (asi tampoco entra una fecha mal escrita, como el año 0026)
        if (agenda.getFechaInicio().isBefore(LocalDate.now())) {
            Agenda original = null;
            if (agenda.getId() != null) {
                original = buscarAgendaPorId(agenda.getId());
            }
            if (original == null || !original.getFechaInicio().equals(agenda.getFechaInicio())) {
                return "No se puede agendar en una fecha que ya paso (" + Utileria.formatoFecha(agenda.getFechaInicio()) + ")";
            }
        }
        // 5) Validar TRASLAPE (solo si este horario va a OCUPAR el espacio)
        if (agenda.getEstadoDisponibilidad() == EstadoDisponibilidad.OCUPADO) {
            List<Agenda> choques = repoAgenda
                    .findByEspacioIdAndEstadoDisponibilidadAndFechaInicioLessThanEqualAndFechaFinGreaterThanEqualAndHoraInicioLessThanAndHoraFinGreaterThan(
                            espacio.getId(), EstadoDisponibilidad.OCUPADO,
                            agenda.getFechaFin(), agenda.getFechaInicio(),
                            agenda.getHoraFin(), agenda.getHoraInicio());

            for (Agenda otra : choques) {
                // Al EDITAR, la agenda se encuentra a si misma: esa no cuenta como choque
                if (!otra.getId().equals(agenda.getId())) {
                    return "El espacio " + espacio.getNombre() + " ya esta ocupado del " + Utileria.formatoFecha(otra.getFechaInicio())
                            + " al " + Utileria.formatoFecha(otra.getFechaFin()) + " de " + otra.getHoraInicio() + " a " + otra.getHoraFin()
                            + " por el evento: " + otra.getEvento().getTitulo();
                }
            }
        }

        // 6) Todo bien: le ponemos los objetos completos (el espacio es el del evento) y guardamos
        agenda.setEvento(evento);
        agenda.setEspacio(espacio);
        repoAgenda.save(agenda);   // sin id -> INSERT | con id -> UPDATE
        return null;
    }

    @Override
    public void eliminarAgenda(Integer id) {
        // Borrado real; primero reviso que el horario exista
        if (repoAgenda.existsById(id)) {
            repoAgenda.deleteById(id);
        }
    }
}

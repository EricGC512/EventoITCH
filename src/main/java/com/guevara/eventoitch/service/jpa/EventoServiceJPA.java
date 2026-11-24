package com.guevara.eventoitch.service.jpa;
import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.Espacio;
import com.guevara.eventoitch.model.EstadoDisponibilidad;
import com.guevara.eventoitch.model.EstadoEspacio;
import com.guevara.eventoitch.model.EstadoEvento;
import com.guevara.eventoitch.model.Evento;
import com.guevara.eventoitch.model.TipoUsuario;
import com.guevara.eventoitch.model.Usuario;
import com.guevara.eventoitch.repositorio.AgendaRepository;
import com.guevara.eventoitch.repositorio.EventoRepository;
import com.guevara.eventoitch.service.IEspacioService;
import com.guevara.eventoitch.service.IEventoService;
import com.guevara.eventoitch.util.Utileria;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.LinkedList;
import java.util.List;
import java.util.Optional;

@Service
public class EventoServiceJPA implements IEventoService {

    @Autowired
    private EventoRepository repoEvento;

    // Un servicio tambien puede usar OTRO servicio.
    // Lo necesitamos para traer el espacio completo y validarlo
    @Autowired
    private IEspacioService espacioService;

    // Usamos el REPOSITORIO de agenda (no el servicio) para evitar un "ciclo":
    // AgendaServiceJPA ya usa a IEventoService. Si EventoServiceJPA usara a IAgendaService,
    // cada uno necesitaria al otro para crearse y Spring no podria arrancar
    @Autowired
    private AgendaRepository repoAgenda;

    @Override
    public List<Evento> buscarTodosEventos() {
        return repoEvento.findAll();
    }

    @Override
    public List<Evento> buscarEventosQuePuedeAdministrar(Usuario usuario) {
        if (usuario.esTipo(TipoUsuario.ADMINISTRADOR)) {
            return repoEvento.findAll();
        }
        return repoEvento.findByOrganizadorId(usuario.getId());
    }

    @Override
    public boolean puedeAdministrar(Evento evento, Usuario usuario) {
        if (evento == null || usuario == null) {
            return false;
        }
        if (usuario.esTipo(TipoUsuario.ADMINISTRADOR)) {
            return true;
        }
        // el organizador, solo si el evento es suyo
        return usuario.esTipo(TipoUsuario.ORGANIZADOR) && evento.getOrganizador() != null
                && evento.getOrganizador().getId().equals(usuario.getId());
    }

    @Override
    public void actualizar(Evento evento) {
        repoEvento.save(evento);
    }

    @Override
    public Evento buscarEventoPorId(Integer id) {
        // Si no existe un evento con ese id regresa null
        Optional<Evento> optional = repoEvento.findById(id);
        if (optional.isPresent())
            return optional.get();
        return null;
    }

    @Override
    public List<Evento> buscarEventosPorTitulo(String titulo) {
        return repoEvento.findByTituloContaining(titulo.trim());
    }

    @Override
    public List<Evento> buscarEventosPorLugar(String nombreEspacio) {
        return repoEvento.findByEspacioNombreContaining(nombreEspacio.trim());
    }

    @Override
    public String guardarEvento(Evento evento) {

        // 1) Del formulario solo llega el ID del espacio.
        //    Traemos el espacio COMPLETO de la BD (con su capacidad, estado, etc.)
        Espacio espacio = null;
        if (evento.getEspacio() != null && evento.getEspacio().getId() != null) {
            espacio = espacioService.buscarEspacioActivoPorId(evento.getEspacio().getId());
        }

        // 2) Al registrar un evento hay que validar que el espacio este disponible
        //    (que exista, este activo y no este en MANTENIMIENTO)
        if (espacio == null || espacio.getEstado() != EstadoEspacio.DISPONIBLE) {
            return "El espacio seleccionado no esta disponible";
        }

        // 3) El cupo no puede ser mayor que lo que cabe en el espacio
        if (evento.getCupoMaximo() == null || evento.getCupoMaximo() > espacio.getCapacidad()) {
            return "El cupo maximo no puede ser mayor que la capacidad del espacio ("
                    + espacio.getCapacidad() + " personas)";
        }

        // 3.1) Porcentaje de asistencia para la constancia: de 1 a 100 (si no se escribe, 100)
        if (evento.getPorcentajeAsistencia() == null) {
            evento.setPorcentajeAsistencia(100);
        }
        if (evento.getPorcentajeAsistencia() < 1 || evento.getPorcentajeAsistencia() > 100) {
            return "El porcentaje de asistencia para la constancia debe estar entre 1 y 100";
        }

        // 4) En la Agenda el espacio SIEMPRE es el del evento.
        //    Si se esta EDITANDO, sus horarios se van a mover al espacio elegido,
        //    asi que antes revisamos que ahi no choquen con los horarios de OTRO evento.
        //    Si el evento se CANCELA, sus horarios se liberan y no hace falta revisarlos
        boolean cancelado = evento.getEstado() == EstadoEvento.CANCELADO;
        List<Agenda> horarios = new LinkedList<Agenda>();
        if (evento.getId() != null) {
            horarios = repoAgenda.findByEventoId(evento.getId());
            for (Agenda horario : horarios) {
                if (!cancelado && horario.getEstadoDisponibilidad() == EstadoDisponibilidad.OCUPADO) {
                    List<Agenda> choques = repoAgenda
                            .findByEspacioIdAndEstadoDisponibilidadAndFechaInicioLessThanEqualAndFechaFinGreaterThanEqualAndHoraInicioLessThanAndHoraFinGreaterThan(
                                    espacio.getId(), EstadoDisponibilidad.OCUPADO,
                                    horario.getFechaFin(), horario.getFechaInicio(),
                                    horario.getHoraFin(), horario.getHoraInicio());
                    for (Agenda otra : choques) {
                        // los horarios de ESTE mismo evento no cuentan (se mueven juntos), y tampoco
                        // los que en realidad no comparten ningun dia (por ejemplo, uno entre semana y otro en sabado)
                        if (!otra.getEvento().getId().equals(evento.getId()) && horario.chocaCon(otra)) {
                            return "No se puede cambiar al espacio " + espacio.getNombre() + ": del "
                                    + Utileria.formatoFecha(otra.getFechaInicio()) + " al " + Utileria.formatoFecha(otra.getFechaFin())
                                    + " de " + otra.getHoraInicio() + " a " + otra.getHoraFin()
                                    + " ya esta ocupado por el evento: " + otra.getEvento().getTitulo();
                        }
                    }
                }
            }
        }

        // 5) Todo bien: le ponemos el espacio completo y copiamos "al aire libre"
        evento.setEspacio(espacio);
        evento.setEsAlAireLibre(espacio.getEsAlAireLibre());

        // Sin id -> INSERT   |   Con id -> UPDATE
        repoEvento.save(evento);

        // 6) Los horarios del evento quedan en el mismo espacio que el evento.
        //    Si se cancelo, ademas quedan DISPONIBLES (ya no apartan el espacio)
        for (Agenda horario : horarios) {
            horario.setEspacio(espacio);
            if (cancelado) {
                horario.setEstadoDisponibilidad(EstadoDisponibilidad.DISPONIBLE);
            }
        }
        repoAgenda.saveAll(horarios);

        // null significa "no hubo error"
        return null;
    }

    @Override
    public void eliminarEvento(Integer id) {
        // Si el evento tiene horarios, la llave foranea de agenda no deja borrarlo
        // y se lanza DataIntegrityViolationException (el controlador la atrapa)
        repoEvento.deleteById(id);
    }

}
package com.guevara.eventoitch.service.jpa;

import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.EstadoEvento;
import com.guevara.eventoitch.model.EstadoInscripcion;
import com.guevara.eventoitch.model.Evento;
import com.guevara.eventoitch.model.Inscripcion;
import com.guevara.eventoitch.model.Usuario;
import com.guevara.eventoitch.repositorio.InscripcionRepository;
import com.guevara.eventoitch.service.IAgendaService;
import com.guevara.eventoitch.service.IEventoService;
import com.guevara.eventoitch.service.IInscripcionService;
import com.guevara.eventoitch.service.INotificacionService;
import com.guevara.eventoitch.service.IUsuarioService;
import com.guevara.eventoitch.util.Utileria;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.LinkedList;
import java.util.List;
import java.util.Optional;

@Service
public class InscripcionServiceJPA implements IInscripcionService {

    // Estados que "apartan" algo en el evento: un lugar o un turno en la lista de espera
    private static final List<EstadoInscripcion> ESTADOS_ACTIVOS =
            List.of(EstadoInscripcion.INSCRITO, EstadoInscripcion.EN_LISTA_ESPERA);

    @Autowired
    private InscripcionRepository repoInscripcion;

    @Autowired
    private IEventoService eventoService;

    @Autowired
    private IAgendaService agendaService;

    @Autowired
    private IUsuarioService usuarioService;

    @Autowired
    private INotificacionService notificacionService;

    // ===================== CONSULTAS =====================

    @Override
    public List<Inscripcion> buscarTodas() {
        return repoInscripcion.findAll(Sort.by(Sort.Direction.ASC, "fechaInscripcion", "id"));
    }

    @Override
    public Inscripcion buscarPorId(Integer id) {
        Optional<Inscripcion> optional = repoInscripcion.findById(id);
        if (optional.isPresent())
            return optional.get();
        return null;
    }

    @Override
    public List<Inscripcion> buscarPorEvento(Integer idEvento) {
        return repoInscripcion.findByEventoIdOrderByFechaInscripcionAscIdAsc(idEvento);
    }

    @Override
    public List<Inscripcion> buscarPorEventoYEstado(Integer idEvento, EstadoInscripcion estado) {
        return repoInscripcion.findByEventoIdAndEstadoOrderByFechaInscripcionAscIdAsc(idEvento, estado);
    }

    @Override
    public List<Inscripcion> buscarPorParticipante(Integer idUsuario) {
        return repoInscripcion.findByEstudianteIdOrderByFechaInscripcionDesc(idUsuario);
    }

    @Override
    public Inscripcion buscarPorEventoYParticipante(Integer idEvento, Integer idUsuario) {
        return repoInscripcion.findByEventoIdAndEstudianteId(idEvento, idUsuario);
    }

    @Override
    public Inscripcion buscarPorEventoYNumeroControl(Integer idEvento, String numeroControl) {
        return repoInscripcion.findByEventoIdAndEstudianteNumeroControl(idEvento, numeroControl);
    }

    @Override
    public long contarInscritos(Integer idEvento) {
        return repoInscripcion.countByEventoIdAndEstado(idEvento, EstadoInscripcion.INSCRITO);
    }

    @Override
    public int posicionEnListaEspera(Inscripcion inscripcion) {
        if (inscripcion.getEstado() != EstadoInscripcion.EN_LISTA_ESPERA) {
            return 0;
        }
        // La lista ya viene ordenada por orden de llegada: su posicion es su lugar en la lista + 1
        List<Inscripcion> espera = buscarPorEventoYEstado(inscripcion.getEvento().getId(),
                EstadoInscripcion.EN_LISTA_ESPERA);
        for (int i = 0; i < espera.size(); i++) {
            if (espera.get(i).getId().equals(inscripcion.getId())) {
                return i + 1;
            }
        }
        return 0;
    }

    @Override
    public boolean aceptaInscripciones(Evento evento) {
        if (evento == null || evento.getEstado() == EstadoEvento.CANCELADO
                || evento.getEstado() == EstadoEvento.FINALIZADO) {
            return false;
        }
        Agenda agenda = agendaService.buscarAgendaDeEvento(evento.getId());
        return agenda != null && !agenda.isYaInicio();
    }

    @Override
    public boolean sePuedeDarDeBaja(Inscripcion inscripcion) {
        if (!ESTADOS_ACTIVOS.contains(inscripcion.getEstado())) {
            return false;
        }
        Agenda agenda = agendaService.buscarAgendaDeEvento(inscripcion.getEvento().getId());
        return agenda == null || !agenda.isYaInicio();
    }

    @Override
    public boolean estaRegistrado(Integer idEvento, Integer idUsuario) {
        Inscripcion inscripcion = repoInscripcion.findByEventoIdAndEstudianteId(idEvento, idUsuario);
        return inscripcion != null && ESTADOS_ACTIVOS.contains(inscripcion.getEstado());
    }

    // ===================== INSCRIBIR =====================
    // Las reglas se revisan en orden; en cuanto una falla, regreso su mensaje

    @Override
    public String inscribir(Integer idEvento, Integer idUsuario) {

        // 1) El evento debe existir y seguir abierto (ni cancelado ni finalizado)
        Evento evento = null;
        if (idEvento != null) {
            evento = eventoService.buscarEventoPorId(idEvento);
        }
        if (evento == null) {
            return "Selecciona un evento valido";
        }
        if (evento.getEstado() == EstadoEvento.CANCELADO || evento.getEstado() == EstadoEvento.FINALIZADO) {
            return "El evento " + evento.getTitulo() + " esta " + evento.getEstado()
                    + " y ya no recibe inscripciones";
        }

        // 2) Debe tener su horario en la agenda y todavia no haber empezado
        Agenda agenda = agendaService.buscarAgendaDeEvento(evento.getId());
        if (agenda == null) {
            return "El evento " + evento.getTitulo() + " todavia no tiene horario en la agenda";
        }
        if (agenda.isYaInicio()) {
            return "El evento " + evento.getTitulo() + " ya comenzo; ya no se aceptan inscripciones";
        }

        // 3) La persona debe existir, estar activa y ser estudiante, docente o invitado
        Usuario usuario = null;
        if (idUsuario != null) {
            usuario = usuarioService.buscarUsuarioPorId(idUsuario);
        }
        if (!usuarioService.puedeInscribirse(usuario)) {
            return "Selecciona un participante valido (estudiante, docente o invitado activo)";
        }

        // 4) No puede inscribirse dos veces al mismo evento
        Inscripcion inscripcion = repoInscripcion.findByEventoIdAndEstudianteId(evento.getId(), usuario.getId());
        if (inscripcion != null && ESTADOS_ACTIVOS.contains(inscripcion.getEstado())) {
            return usuario.getNombre() + " ya tiene un registro en este evento (" + inscripcion.getEstado() + ")";
        }

        // 5) No puede estar en dos eventos a la misma hora.
        //    Reviso los eventos donde ya esta inscrito o en lista de espera
        List<Inscripcion> otras = repoInscripcion.findByEstudianteIdAndEstadoIn(usuario.getId(), ESTADOS_ACTIVOS);
        for (Inscripcion otra : otras) {
            Evento otroEvento = otra.getEvento();
            if (otroEvento.getEstado() == EstadoEvento.CANCELADO || otroEvento.getEstado() == EstadoEvento.FINALIZADO) {
                continue;   // ese evento ya no cuenta
            }
            Agenda otraAgenda = agendaService.buscarAgendaDeEvento(otroEvento.getId());
            if (otraAgenda != null && agenda.chocaCon(otraAgenda)) {
                return usuario.getNombre() + " ya tiene un registro en " + otroEvento.getTitulo() + " ("
                        + Utileria.describirHorario(otraAgenda) + ") y se cruza con este evento";
            }
        }

        // 6) Todo bien. Si ya se habia dado de baja antes, reutilizo su registro,
        //    pero con la fecha de AHORA: vuelve a la fila como si fuera nuevo (al final)
        if (inscripcion == null) {
            inscripcion = new Inscripcion();
            inscripcion.setEvento(evento);
            inscripcion.setEstudiante(usuario);
        }
        inscripcion.setFechaInscripcion(LocalDateTime.now());
        inscripcion.setRecordatorioEnviado(false);

        // 7) Hay lugar si los INSCRITOS todavia no llenan el cupo
        if (contarInscritos(evento.getId()) < evento.getCupoMaximo()) {
            inscripcion.setEstado(EstadoInscripcion.INSCRITO);
            repoInscripcion.save(inscripcion);
            notificacionService.enviar(usuario, "Inscripción confirmada",
                    "Tu lugar en " + evento.getTitulo() + " quedó confirmado: " + Utileria.describirHorario(agenda)
                            + ", en " + evento.getEspacio().getNombre()
                            + ". Recuerda que necesitas asistir todos los días para recibir tu constancia.");
        } else {
            inscripcion.setEstado(EstadoInscripcion.EN_LISTA_ESPERA);
            repoInscripcion.save(inscripcion);
            notificacionService.enviar(usuario, "Estás en lista de espera",
                    "El cupo de " + evento.getTitulo() + " está lleno. Quedaste en la lista de espera, posición "
                            + posicionEnListaEspera(inscripcion)
                            + ". Si alguien se da de baja antes de que empiece el evento, entras en su lugar y te avisamos.");
        }
        System.out.println("Inscripcion guardada: " + inscripcion);
        return null;
    }

    // ===================== CANCELAR =====================

    @Override
    public String cancelar(Integer idInscripcion) {
        Inscripcion inscripcion = buscarPorId(idInscripcion);
        if (inscripcion == null) {
            return "No se encontro la inscripcion";
        }
        if (!ESTADOS_ACTIVOS.contains(inscripcion.getEstado())) {
            return "Esta inscripcion ya estaba " + inscripcion.getEstado();
        }
        Evento evento = inscripcion.getEvento();
        Agenda agenda = agendaService.buscarAgendaDeEvento(evento.getId());
        if (agenda != null && agenda.isYaInicio()) {
            return "El evento " + evento.getTitulo() + " ya comenzo; ya no se pueden dar de baja inscripciones";
        }

        // Guardo si tenia lugar ANTES de cambiarle el estado
        boolean liberaLugar = inscripcion.getEstado() == EstadoInscripcion.INSCRITO;

        inscripcion.setEstado(EstadoInscripcion.CANCELADO);
        repoInscripcion.save(inscripcion);
        notificacionService.enviar(inscripcion.getEstudiante(), "Inscripción cancelada",
                "Se canceló tu registro en " + evento.getTitulo() + ".");

        // Si dejo un lugar libre, la lista de espera se recorre
        if (liberaLugar) {
            promoverListaEspera(evento);
        }
        return null;
    }

    // ===================== LISTA DE ESPERA =====================
    // Mientras haya lugares libres y gente esperando, entra el primero de la fila.
    // Como la lista esta ordenada por fecha de inscripcion, todos los demas "se recorren" solos:
    // el que era 2 ahora es 1, el 3 ahora es 2, etc.
    private void promoverListaEspera(Evento evento) {
        List<Inscripcion> espera = buscarPorEventoYEstado(evento.getId(), EstadoInscripcion.EN_LISTA_ESPERA);
        long inscritos = contarInscritos(evento.getId());

        for (Inscripcion siguiente : espera) {
            if (inscritos >= evento.getCupoMaximo()) {
                break;   // ya no hay lugares
            }
            siguiente.setEstado(EstadoInscripcion.INSCRITO);
            repoInscripcion.save(siguiente);
            inscritos++;
            notificacionService.enviar(siguiente.getEstudiante(), "¡Se liberó un lugar! Ya estás dentro",
                    "Se abrió un lugar en " + evento.getTitulo()
                            + " y, como seguías en la lista de espera, ahora ya tienes lugar (INSCRITO).");
            System.out.println("Pasa de lista de espera a inscrito: " + siguiente);
        }
    }

    // ===================== CAMBIOS DEL EVENTO =====================

    @Override
    public void actualizarPorCambioDeEvento(Evento evento, EstadoEvento estadoAnterior, Integer cupoAnterior) {
        EstadoEvento estado = evento.getEstado();
        List<Inscripcion> activas = new LinkedList<Inscripcion>();
        activas.addAll(buscarPorEventoYEstado(evento.getId(), EstadoInscripcion.INSCRITO));
        activas.addAll(buscarPorEventoYEstado(evento.getId(), EstadoInscripcion.EN_LISTA_ESPERA));

        // 1) Se CANCELO: todas las inscripciones se cancelan y se avisa a todos
        if (estado == EstadoEvento.CANCELADO && estadoAnterior != EstadoEvento.CANCELADO) {
            for (Inscripcion inscripcion : activas) {
                inscripcion.setEstado(EstadoInscripcion.CANCELADO);
                repoInscripcion.save(inscripcion);
                notificacionService.enviar(inscripcion.getEstudiante(), "Evento cancelado",
                        "El evento " + evento.getTitulo() + " fue cancelado por el organizador. "
                                + "Tu registro quedó cancelado.");
            }
            return;
        }

        // 2) Se REPROGRAMO o CAMBIO DE UBICACION: las inscripciones siguen igual, solo se avisa
        if (estado != estadoAnterior
                && (estado == EstadoEvento.REPROGRAMADO || estado == EstadoEvento.CAMBIO_UBICACION)) {
            String titulo = estado == EstadoEvento.REPROGRAMADO ? "Evento reprogramado" : "Cambio de lugar";
            String mensaje = "El evento " + evento.getTitulo() + " cambió a " + estado + ". Lugar: "
                    + evento.getEspacio().getNombre() + ". Tu registro sigue igual; revisa la fecha y el horario en la agenda.";
            for (Inscripcion inscripcion : activas) {
                notificacionService.enviar(inscripcion.getEstudiante(), titulo, mensaje);
            }
        }

        // 3) Subio el cupo: entran los primeros de la lista de espera (si el evento no ha empezado)
        if (cupoAnterior != null && evento.getCupoMaximo() > cupoAnterior) {
            Agenda agenda = agendaService.buscarAgendaDeEvento(evento.getId());
            if (agenda == null || !agenda.isYaInicio()) {
                promoverListaEspera(evento);
            }
        }
    }

    @Override
    public void avisarCambioDeHorario(Evento evento, Agenda agenda) {
        List<Inscripcion> activas = new LinkedList<Inscripcion>();
        activas.addAll(buscarPorEventoYEstado(evento.getId(), EstadoInscripcion.INSCRITO));
        activas.addAll(buscarPorEventoYEstado(evento.getId(), EstadoInscripcion.EN_LISTA_ESPERA));
        for (Inscripcion inscripcion : activas) {
            notificacionService.enviar(inscripcion.getEstudiante(), "Cambio de horario",
                    "El evento " + evento.getTitulo() + " ahora será " + Utileria.describirHorario(agenda)
                            + ", en " + evento.getEspacio().getNombre() + ".");
            // con la fecha nueva le toca otro recordatorio
            inscripcion.setRecordatorioEnviado(false);
            repoInscripcion.save(inscripcion);
        }
    }

    // ===================== REVISION DE EVENTOS =====================
    // No hay un proceso que corra solo a cierta hora: esta revision se hace cada vez que
    // alguien abre una pagina del sistema (la llama RevisionAdvice). Asi, en cuanto alguien
    // entra despues de la hora de inicio, los que seguian en espera quedan SIN_CUPO

    @Override
    public void revisarEventos() {
        LocalDateTime ahora = LocalDateTime.now();

        for (Agenda agenda : agendaService.buscarTodasAgendas()) {
            Evento evento = agenda.getEvento();
            if (evento.getEstado() == EstadoEvento.CANCELADO || evento.getEstado() == EstadoEvento.FINALIZADO) {
                continue;
            }

            if (agenda.isYaInicio()) {
                // 1) Ya empezo: los que siguen esperando ya no alcanzaron lugar
                for (Inscripcion inscripcion : buscarPorEventoYEstado(evento.getId(), EstadoInscripcion.EN_LISTA_ESPERA)) {
                    inscripcion.setEstado(EstadoInscripcion.SIN_CUPO);
                    repoInscripcion.save(inscripcion);
                    notificacionService.enviar(inscripcion.getEstudiante(), "No alcanzaste cupo",
                            "El evento " + evento.getTitulo() + " ya comenzó y no se liberó ningún lugar. "
                                    + "Tu registro quedó como SIN CUPO.");
                }
            } else if (!ahora.isBefore(agenda.getMomentoInicio().minusDays(1))) {
                // 2) Empieza en menos de 24 horas: recordatorio a los inscritos (una sola vez)
                for (Inscripcion inscripcion : buscarPorEventoYEstado(evento.getId(), EstadoInscripcion.INSCRITO)) {
                    if (!Boolean.TRUE.equals(inscripcion.getRecordatorioEnviado())) {
                        inscripcion.setRecordatorioEnviado(true);
                        repoInscripcion.save(inscripcion);
                        // Si el evento empieza hoy mismo, el aviso dice "hoy"; si no, "mañana"
                        String cuando = agenda.getFechaInicio().equals(ahora.toLocalDate()) ? "hoy" : "mañana";
                        notificacionService.enviar(inscripcion.getEstudiante(), "Recordatorio: tu evento es " + cuando,
                                "Te recordamos que " + evento.getTitulo() + " es " + Utileria.describirHorario(agenda)
                                        + ", en " + evento.getEspacio().getNombre()
                                        + ". No olvides tu código QR de cada día.");
                    }
                }
            }
        }
    }

    // ===================== BUSQUEDAS =====================

    @Override
    public List<Inscripcion> buscarPorNombreEvento(String titulo) {
        return repoInscripcion.findByEventoTituloContainingOrderByFechaInscripcionAsc(titulo.trim());
    }

    @Override
    public List<Inscripcion> buscarPorNombreParticipante(String nombre) {
        return repoInscripcion.findByEstudianteNombreContainingOrderByFechaInscripcionAsc(nombre.trim());
    }
}

package com.guevara.eventoitch.service.jpa;

import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.Asistencia;
import com.guevara.eventoitch.model.CodigoQR;
import com.guevara.eventoitch.model.EstadoEvento;
import com.guevara.eventoitch.model.EstadoInscripcion;
import com.guevara.eventoitch.model.Evento;
import com.guevara.eventoitch.model.Inscripcion;
import com.guevara.eventoitch.model.MetodoValidacion;
import com.guevara.eventoitch.repositorio.AsistenciaRepository;
import com.guevara.eventoitch.service.IAgendaService;
import com.guevara.eventoitch.service.IAsistenciaService;
import com.guevara.eventoitch.service.ICodigoQRService;
import com.guevara.eventoitch.service.IInscripcionService;
import com.guevara.eventoitch.util.Utileria;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;

@Service
public class AsistenciaServiceJPA implements IAsistenciaService {

    // Minutos antes de la hora de inicio en que ya se puede pasar asistencia
    private static final int MINUTOS_ANTES = 30;

    @Autowired
    private AsistenciaRepository repoAsistencia;

    @Autowired
    private ICodigoQRService codigoQRService;

    @Autowired
    private IInscripcionService inscripcionService;

    @Autowired
    private IAgendaService agendaService;

    // ===================== CONSULTAS =====================

    @Override
    public List<Asistencia> buscarTodas() {
        return repoAsistencia.findAll(Sort.by(Sort.Direction.DESC, "fechaHoraEntrada"));
    }

    @Override
    public List<Asistencia> buscarPorEvento(Integer idEvento) {
        return repoAsistencia.findByEventoIdOrderByFechaHoraEntradaAsc(idEvento);
    }

    @Override
    public List<Asistencia> buscarPorInscripcion(Integer idInscripcion) {
        return repoAsistencia.findByInscripcionIdOrderByFechaHoraEntradaAsc(idInscripcion);
    }

    @Override
    public long contarAsistencias(Integer idInscripcion) {
        return repoAsistencia.countByInscripcionId(idInscripcion);
    }

    @Override
    public boolean asistioElDia(Integer idInscripcion, LocalDate dia) {
        // Del inicio del dia (00:00) al ultimo instante (23:59:59.999...)
        LocalDateTime desde = dia.atStartOfDay();
        LocalDateTime hasta = dia.atTime(LocalTime.MAX);
        return !repoAsistencia.findByInscripcionIdAndFechaHoraEntradaBetween(idInscripcion, desde, hasta).isEmpty();
    }

    @Override
    public boolean registroAbierto(Evento evento) {
        if (evento.getEstado() == EstadoEvento.CANCELADO || evento.getEstado() == EstadoEvento.FINALIZADO) {
            return false;
        }
        Agenda agenda = agendaService.buscarAgendaDeEvento(evento.getId());
        if (agenda == null) {
            return false;
        }
        LocalDateTime ahora = LocalDateTime.now();
        LocalDate hoy = ahora.toLocalDate();
        if (hoy.isBefore(agenda.getFechaInicio()) || hoy.isAfter(agenda.getFechaFin())) {
            return false;
        }
        LocalDateTime abre = LocalDateTime.of(hoy, agenda.getHoraInicio()).minusMinutes(MINUTOS_ANTES);
        LocalDateTime cierra = LocalDateTime.of(hoy, agenda.getHoraFin());
        return !ahora.isBefore(abre) && !ahora.isAfter(cierra);
    }

    // ===================== REGISTRAR CON QR =====================

    @Override
    public String registrarConQR(String codigoHash) {
        // 1) El codigo debe existir
        if (codigoHash == null || codigoHash.isBlank()) {
            return "Escribe o escanea un codigo QR";
        }
        CodigoQR codigo = codigoQRService.buscarPorCodigo(codigoHash);
        if (codigo == null) {
            return "El codigo QR no existe en el sistema";
        }
        // 2) Cada QR solo sirve una vez
        if (Boolean.TRUE.equals(codigo.getFueUsado())) {
            return "Este codigo QR ya se uso";
        }
        // 3) Cada QR es de un dia: solo sirve ese dia
        LocalDate hoy = LocalDate.now();
        if (!codigo.getFechaValida().equals(hoy)) {
            return "Este codigo QR es del dia " + Utileria.formatoFecha(codigo.getFechaValida())
                    + "; hoy no sirve";
        }

        // 4) Las mismas reglas que la asistencia manual (inscripcion, evento y horario)
        String error = registrar(codigo.getInscripcion(), MetodoValidacion.QR);
        if (error != null) {
            return error;
        }

        // 5) El QR queda usado
        codigo.setFueUsado(true);
        codigoQRService.guardar(codigo);
        return null;
    }

    // ===================== REGISTRAR MANUAL =====================

    @Override
    public String registrarManual(Integer idInscripcion) {
        Inscripcion inscripcion = inscripcionService.buscarPorId(idInscripcion);
        if (inscripcion == null) {
            return "No se encontro la inscripcion";
        }
        String error = registrar(inscripcion, MetodoValidacion.MANUAL);
        if (error != null) {
            return error;
        }
        // Si ya tenia QR para hoy, tambien queda usado (para que no lo vuelva a pasar)
        CodigoQR codigo = codigoQRService.buscarPorInscripcionYDia(idInscripcion, LocalDate.now());
        if (codigo != null) {
            codigo.setFueUsado(true);
            codigoQRService.guardar(codigo);
        }
        return null;
    }

    // ===================== REGISTRO RAPIDO POR NUMERO DE CONTROL =====================

    @Override
    public String registrarPorNumeroControl(Integer idEvento, String numeroControl) {
        if (numeroControl == null || numeroControl.isBlank()) {
            return "Escribe el numero de control (o RFC)";
        }
        Inscripcion inscripcion = inscripcionService.buscarPorEventoYNumeroControl(idEvento, numeroControl.trim());
        if (inscripcion == null) {
            return "Nadie con el numero de control " + numeroControl.trim() + " esta registrado en este evento";
        }
        // Mismas reglas que el registro manual (y deja usado su QR de hoy)
        return registrarManual(inscripcion.getId());
    }

    // ===================== PASE DE LISTA (VARIOS A LA VEZ) =====================

    @Override
    public int registrarVarios(List<Integer> idsInscripcion, List<String> errores) {
        int registrados = 0;
        if (idsInscripcion == null) {
            return 0;
        }
        for (Integer idInscripcion : idsInscripcion) {
            String error = registrarManual(idInscripcion);
            if (error == null) {
                registrados++;
            } else {
                errores.add(error);
            }
        }
        return registrados;
    }

    // ===================== REGLAS EN COMUN =====================
    // Revisa que la persona pueda entrar HOY y guarda la asistencia
    private String registrar(Inscripcion inscripcion, MetodoValidacion metodo) {

        // 1) Debe tener lugar en el evento
        if (inscripcion.getEstado() != EstadoInscripcion.INSCRITO) {
            return inscripcion.getEstudiante().getNombre() + " no tiene lugar en el evento (su inscripcion esta "
                    + inscripcion.getEstado() + ")";
        }
        // 2) El evento no debe estar cancelado ni finalizado
        if (inscripcion.getEvento().getEstado() == EstadoEvento.CANCELADO
                || inscripcion.getEvento().getEstado() == EstadoEvento.FINALIZADO) {
            return "El evento esta " + inscripcion.getEvento().getEstado();
        }
        Agenda agenda = agendaService.buscarAgendaDeEvento(inscripcion.getEvento().getId());
        if (agenda == null) {
            return "El evento no tiene horario en la agenda";
        }

        // 3) Hoy debe ser uno de los dias del evento
        LocalDateTime ahora = LocalDateTime.now();
        LocalDate hoy = ahora.toLocalDate();
        if (hoy.isBefore(agenda.getFechaInicio()) || hoy.isAfter(agenda.getFechaFin())) {
            return "Hoy no hay evento. El evento es " + Utileria.describirHorario(agenda);
        }

        // 4) Se puede entrar desde 30 minutos antes hasta la hora de fin.
        //    Llegar tarde SI cuenta, mientras no haya terminado el horario del dia
        LocalDateTime abre = LocalDateTime.of(hoy, agenda.getHoraInicio()).minusMinutes(MINUTOS_ANTES);
        LocalDateTime cierra = LocalDateTime.of(hoy, agenda.getHoraFin());
        if (ahora.isBefore(abre)) {
            return "Todavia es temprano: la asistencia se abre a las " + abre.toLocalTime()
                    + " (30 minutos antes del inicio)";
        }
        if (ahora.isAfter(cierra)) {
            return "El horario de hoy ya termino (" + agenda.getHoraFin() + "); ya no se puede registrar asistencia";
        }

        // 5) Una sola asistencia por dia
        if (asistioElDia(inscripcion.getId(), hoy)) {
            return inscripcion.getEstudiante().getNombre() + " ya tiene registrada su asistencia de hoy";
        }

        // 6) Todo bien: se guarda la asistencia
        Asistencia asistencia = new Asistencia();
        asistencia.setInscripcion(inscripcion);
        asistencia.setEvento(inscripcion.getEvento());
        asistencia.setEstudiante(inscripcion.getEstudiante());
        asistencia.setFechaHoraEntrada(ahora);
        asistencia.setMetodoValidacion(metodo);
        asistencia.setAsistio(true);
        repoAsistencia.save(asistencia);
        System.out.println("Asistencia registrada: " + asistencia);
        return null;
    }

    // ===================== BUSQUEDAS =====================

    @Override
    public List<Asistencia> buscarPorNombreEvento(String titulo) {
        return repoAsistencia.findByEventoTituloContainingOrderByFechaHoraEntradaDesc(titulo.trim());
    }

    @Override
    public List<Asistencia> buscarPorNombreParticipante(String nombre) {
        return repoAsistencia.findByEstudianteNombreContainingOrderByFechaHoraEntradaDesc(nombre.trim());
    }
}

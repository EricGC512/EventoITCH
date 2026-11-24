package com.guevara.eventoitch.service.jpa;

import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.Constancia;
import com.guevara.eventoitch.model.EstadoEvento;
import com.guevara.eventoitch.model.EstadoInscripcion;
import com.guevara.eventoitch.model.Evento;
import com.guevara.eventoitch.model.Inscripcion;
import com.guevara.eventoitch.model.Reporte;
import com.guevara.eventoitch.model.TipoReporte;
import com.guevara.eventoitch.model.TipoUsuario;
import com.guevara.eventoitch.model.Usuario;
import com.guevara.eventoitch.repositorio.ReporteRepository;
import com.guevara.eventoitch.service.IAgendaService;
import com.guevara.eventoitch.service.IAsistenciaService;
import com.guevara.eventoitch.service.IConstanciaService;
import com.guevara.eventoitch.service.IEventoService;
import com.guevara.eventoitch.service.IInscripcionService;
import com.guevara.eventoitch.service.IReporteService;
import com.guevara.eventoitch.util.Utileria;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.LinkedList;
import java.util.List;
import java.util.Map;
import java.util.Optional;

// Cada reporte se arma como texto: la primera linea son los encabezados y cada linea siguiente es
// un renglon, con las columnas separadas por "|". Asi se guarda en la columna datosResumen
@Service
public class ReporteServiceJPA implements IReporteService {

    @Autowired
    private ReporteRepository repoReporte;

    @Autowired
    private IAgendaService agendaService;

    @Autowired
    private IEventoService eventoService;

    @Autowired
    private IInscripcionService inscripcionService;

    @Autowired
    private IAsistenciaService asistenciaService;

    @Autowired
    private IConstanciaService constanciaService;

    @Override
    public List<Reporte> buscarReportesDe(Usuario usuario) {
        if (usuario.esTipo(TipoUsuario.ADMINISTRADOR)) {
            return repoReporte.findAll(Sort.by(Sort.Direction.DESC, "fechaGeneracion", "id"));
        }
        return repoReporte.findByUsuarioIdOrderByFechaGeneracionDesc(usuario.getId());
    }

    @Override
    public Reporte buscarPorId(Integer id) {
        Optional<Reporte> optional = repoReporte.findById(id);
        if (optional.isPresent())
            return optional.get();
        return null;
    }

    @Override
    public Reporte generar(TipoReporte tipo, LocalDate desde, LocalDate hasta, Usuario usuario) {
        // 1) Los eventos que tienen algun dia dentro del rango y que el usuario puede ver
        List<Agenda> agendas = new LinkedList<Agenda>();
        for (Agenda agenda : agendaService.buscarPorRangoFechas(desde, hasta)) {
            if (eventoService.puedeAdministrar(agenda.getEvento(), usuario)) {
                agendas.add(agenda);
            }
        }

        // 2) Se arma la tabla segun el tipo de reporte
        String datos;
        if (tipo == TipoReporte.ASISTENCIA_POR_EVENTO) {
            datos = asistenciaPorEvento(agendas);
        } else if (tipo == TipoReporte.PARTICIPACION_POR_CATEGORIA) {
            datos = participacionPorCategoria(agendas);
        } else if (tipo == TipoReporte.EVENTOS_POR_ESTADO) {
            datos = eventosPorEstado(agendas);
        } else {
            datos = participacionPorTipoUsuario(agendas);
        }

        // 3) Se guarda
        Reporte reporte = new Reporte();
        reporte.setTipoReporte(tipo);
        reporte.setParametrosFiltro("Del " + Utileria.formatoFecha(desde) + " al " + Utileria.formatoFecha(hasta)
                + (usuario.esTipo(TipoUsuario.ADMINISTRADOR) ? " (todos los eventos)"
                : " (eventos de " + usuario.getNombre() + " " + usuario.getApellidos() + ")"));
        reporte.setFechaGeneracion(LocalDateTime.now());
        reporte.setDatosResumen(datos);
        reporte.setUsuario(usuario);
        repoReporte.save(reporte);
        System.out.println("Reporte generado: " + reporte);
        return reporte;
    }

    // ===================== 1) ASISTENCIA POR EVENTO =====================
    // Un renglon por evento: cuantos inscritos, cuantas asistencias y el porcentaje de asistencia.
    // % de asistencia = asistencias registradas / (inscritos x dias del evento)
    private String asistenciaPorEvento(List<Agenda> agendas) {
        String datos = "Evento|Fechas|Días|Inscritos|Asistencias|% de asistencia|Constancias";
        for (Agenda agenda : agendas) {
            Evento evento = agenda.getEvento();
            List<Inscripcion> inscritos = inscripcionService.buscarPorEventoYEstado(evento.getId(), EstadoInscripcion.INSCRITO);
            long asistencias = 0;
            for (Inscripcion inscripcion : inscritos) {
                asistencias += asistenciaService.contarAsistencias(inscripcion.getId());
            }
            long posibles = inscritos.size() * agenda.getTotalDias();
            long porcentaje = posibles == 0 ? 0 : asistencias * 100 / posibles;
            datos += "\n" + evento.getTitulo()
                    + "|" + Utileria.formatoFecha(agenda.getFechaInicio()) + " - " + Utileria.formatoFecha(agenda.getFechaFin())
                    + "|" + agenda.getTotalDias()
                    + "|" + inscritos.size()
                    + "|" + asistencias
                    + "|" + porcentaje + "%"
                    + "|" + constanciaService.buscarPorEvento(evento.getId()).size();
        }
        return datos;
    }

    // ===================== 2) PARTICIPACION POR CATEGORIA =====================
    // Un renglon por categoria. LinkedHashMap guarda pares clave -> valor y respeta el orden en que se agregan.
    // El valor es un arreglo con 4 contadores: [eventos, inscritos, asistieron, constancias]
    private String participacionPorCategoria(List<Agenda> agendas) {
        Map<String, long[]> conteo = new LinkedHashMap<String, long[]>();
        for (Agenda agenda : agendas) {
            Evento evento = agenda.getEvento();
            String categoria = evento.getCategoria() != null ? evento.getCategoria().getNombre() : "Sin categoría";
            if (!conteo.containsKey(categoria)) {
                conteo.put(categoria, new long[4]);
            }
            long[] contadores = conteo.get(categoria);
            contadores[0]++;
            sumarParticipacion(evento, contadores);
        }
        String datos = "Categoría|Eventos|Inscritos|Asistieron al menos un día|Constancias";
        for (String categoria : conteo.keySet()) {
            long[] c = conteo.get(categoria);
            datos += "\n" + categoria + "|" + c[0] + "|" + c[1] + "|" + c[2] + "|" + c[3];
        }
        return datos;
    }

    // Suma al arreglo los inscritos [1], los que asistieron al menos un dia [2] y las constancias [3] de un evento
    private void sumarParticipacion(Evento evento, long[] contadores) {
        for (Inscripcion inscripcion : inscripcionService.buscarPorEventoYEstado(evento.getId(), EstadoInscripcion.INSCRITO)) {
            contadores[1]++;
            if (asistenciaService.contarAsistencias(inscripcion.getId()) > 0) {
                contadores[2]++;
            }
        }
        contadores[3] += constanciaService.buscarPorEvento(evento.getId()).size();
    }

    // ===================== 3) EVENTOS POR ESTADO =====================
    private String eventosPorEstado(List<Agenda> agendas) {
        String datos = "Estado|Eventos";
        long total = 0;
        // EstadoEvento.values() regresa todos los valores del enum (PROGRAMADO, EN_RIESGO, ...)
        for (EstadoEvento estado : EstadoEvento.values()) {
            long cantidad = 0;
            for (Agenda agenda : agendas) {
                if (agenda.getEvento().getEstado() == estado) {
                    cantidad++;
                }
            }
            total += cantidad;
            datos += "\n" + estado + "|" + cantidad;
        }
        datos += "\nTOTAL|" + total;
        return datos;
    }

    // ===================== 4) PARTICIPACION POR TIPO DE USUARIO =====================
    // El valor es un arreglo con 3 contadores: [inscritos, asistieron, constancias]
    private String participacionPorTipoUsuario(List<Agenda> agendas) {
        Map<String, long[]> conteo = new LinkedHashMap<String, long[]>();
        for (Agenda agenda : agendas) {
            Evento evento = agenda.getEvento();
            for (Inscripcion inscripcion : inscripcionService.buscarPorEventoYEstado(evento.getId(), EstadoInscripcion.INSCRITO)) {
                String tipo = inscripcion.getEstudiante().getTipoUsuario().getNombre();
                if (!conteo.containsKey(tipo)) {
                    conteo.put(tipo, new long[3]);
                }
                long[] contadores = conteo.get(tipo);
                contadores[0]++;
                if (asistenciaService.contarAsistencias(inscripcion.getId()) > 0) {
                    contadores[1]++;
                }
                // la constancia de esa persona en ese evento (si ya se genero)
                for (Constancia constancia : constanciaService.buscarPorEvento(evento.getId())) {
                    if (constancia.getEstudiante().getId().equals(inscripcion.getEstudiante().getId())) {
                        contadores[2]++;
                    }
                }
            }
        }
        String datos = "Tipo de usuario|Inscritos|Asistieron al menos un día|Constancias";
        for (String tipo : conteo.keySet()) {
            long[] c = conteo.get(tipo);
            datos += "\n" + tipo + "|" + c[0] + "|" + c[1] + "|" + c[2];
        }
        return datos;
    }
}

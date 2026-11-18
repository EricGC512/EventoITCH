package com.guevara.eventoitch.controller;

import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.CodigoQR;
import com.guevara.eventoitch.model.EstadoInscripcion;
import com.guevara.eventoitch.model.Evento;
import com.guevara.eventoitch.model.Inscripcion;
import com.guevara.eventoitch.service.IAgendaService;
import com.guevara.eventoitch.service.IAsistenciaService;
import com.guevara.eventoitch.service.ICodigoQRService;
import com.guevara.eventoitch.service.IEventoService;
import com.guevara.eventoitch.service.IInscripcionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.LinkedList;
import java.util.List;
import java.util.Map;

// Controlador de Asistencia: registro con QR o manual.
// Todas sus rutas empiezan con /asistencia
@Controller
@RequestMapping("/asistencia")
public class AsistenciaController {

    @Autowired
    private IAsistenciaService asistenciaService;

    @Autowired
    private ICodigoQRService codigoQRService;

    @Autowired
    private IInscripcionService inscripcionService;

    @Autowired
    private IEventoService eventoService;

    @Autowired
    private IAgendaService agendaService;

    // ===================== LISTAR =====================
    @GetMapping("/listarasistencia")
    public String listar(Model model) {
        model.addAttribute("listaAsistencia", asistenciaService.buscarTodas());
        return "asistencia/listarAsistencia";
    }

    // ===================== REGISTRAR CON QR =====================

    // Pagina para escribir (o pegar) el codigo de un QR cuando no se tiene celular a la mano
    @GetMapping("/registrarasistencia")
    public String mostrarRegistro() {
        return "asistencia/registrarAsistencia";
    }

    // Esta es la URL que va dentro de cada QR: al escanearlo con la camara del celular
    // se abre esta pagina y se registra la asistencia. URL: /asistencia/validar/3fa9...
    @GetMapping("/validar/{codigo}")
    public String validarDesdeQR(@PathVariable("codigo") String codigo, Model model) {
        return validar(codigo, model);
    }

    // La misma validacion, pero con el codigo escrito en el formulario: /asistencia/validar?codigo=3fa9...
    @GetMapping("/validar")
    public String validarDesdeFormulario(@RequestParam("codigo") String codigo, Model model) {
        return validar(codigo, model);
    }

    private String validar(String codigo, Model model) {
        String error = asistenciaService.registrarConQR(codigo);
        if (error != null) {
            model.addAttribute("error", error);
        } else {
            // Para mostrar de quien fue la asistencia y cuantos dias lleva
            CodigoQR codigoQR = codigoQRService.buscarPorCodigo(codigo);
            Inscripcion inscripcion = codigoQR.getInscripcion();
            Agenda agenda = agendaService.buscarAgendaDeEvento(inscripcion.getEvento().getId());
            model.addAttribute("inscripcion", inscripcion);
            model.addAttribute("diasAsistidos", asistenciaService.contarAsistencias(inscripcion.getId()));
            model.addAttribute("totalDias", agenda.getTotalDias());
            model.addAttribute("msg", "Asistencia registrada con codigo QR");
        }
        return "asistencia/registrarAsistencia";
    }

    // ===================== ASISTENCIA DE UN EVENTO =====================
    // Lista de inscritos con los dias que llevan, el registro rapido por numero de control
    // y el pase de lista con casillas para marcar a varios a la vez
    @GetMapping("/asistenciaevento/{idEvento}")
    public String verAsistenciaDeEvento(@PathVariable("idEvento") Integer idEvento, Model model) {
        Evento evento = eventoService.buscarEventoPorId(idEvento);
        if (evento == null) {
            return "redirect:/evento/listarevento";
        }
        Agenda agenda = agendaService.buscarAgendaDeEvento(idEvento);
        List<Inscripcion> inscritos = inscripcionService.buscarPorEventoYEstado(idEvento, EstadoInscripcion.INSCRITO);
        LocalDate hoy = LocalDate.now();

        // id de la inscripcion -> dias que ha asistido / si ya vino hoy
        Map<Integer, Long> diasAsistidos = new HashMap<Integer, Long>();
        Map<Integer, Boolean> vinoHoy = new HashMap<Integer, Boolean>();
        for (Inscripcion inscripcion : inscritos) {
            diasAsistidos.put(inscripcion.getId(), asistenciaService.contarAsistencias(inscripcion.getId()));
            vinoHoy.put(inscripcion.getId(), asistenciaService.asistioElDia(inscripcion.getId(), hoy));
        }

        // Hoy es uno de los dias del evento?
        boolean hoyHayEvento = agenda != null
                && !hoy.isBefore(agenda.getFechaInicio()) && !hoy.isAfter(agenda.getFechaFin());

        model.addAttribute("evento", evento);
        model.addAttribute("agenda", agenda);
        model.addAttribute("inscritos", inscritos);
        model.addAttribute("diasAsistidos", diasAsistidos);
        model.addAttribute("vinoHoy", vinoHoy);
        model.addAttribute("hoyHayEvento", hoyHayEvento);
        // el boton de asistencia manual solo aparece cuando de verdad se puede registrar
        model.addAttribute("registroAbierto", asistenciaService.registroAbierto(evento));
        model.addAttribute("listaAsistencia", asistenciaService.buscarPorEvento(idEvento));
        return "asistencia/asistenciaEvento";
    }

    // ===================== REGISTRO RAPIDO POR NUMERO DE CONTROL =====================
    // El organizador escribe (o lee con un lector de credenciales) el numero de control y da Enter.
    // Se regresa a la misma pagina, con el cursor listo para el siguiente
    @PostMapping("/marcarpornumero")
    public String marcarPorNumero(@RequestParam("idEvento") Integer idEvento,
                                  @RequestParam("numeroControl") String numeroControl,
                                  RedirectAttributes attributes) {
        String error = asistenciaService.registrarPorNumeroControl(idEvento, numeroControl);
        if (error != null) {
            attributes.addFlashAttribute("error", error);
        } else {
            Inscripcion inscripcion = inscripcionService.buscarPorEventoYNumeroControl(idEvento, numeroControl.trim());
            attributes.addFlashAttribute("msg", "Asistencia registrada: " + inscripcion.getEstudiante().getNombre()
                    + " " + inscripcion.getEstudiante().getApellidos() + " (" + numeroControl.trim() + ")");
        }
        return "redirect:/asistencia/asistenciaevento/" + idEvento;
    }

    // ===================== PASE DE LISTA =====================
    // Llegan los ids de todas las casillas marcadas ("ids") y se registran de una sola vez
    @PostMapping("/marcarvarios")
    public String marcarVarios(@RequestParam("idEvento") Integer idEvento,
                               @RequestParam(value = "ids", required = false) List<Integer> ids,
                               RedirectAttributes attributes) {
        if (ids == null || ids.isEmpty()) {
            attributes.addFlashAttribute("error", "No se selecciono a nadie");
            return "redirect:/asistencia/asistenciaevento/" + idEvento;
        }
        List<String> errores = new LinkedList<String>();
        int registrados = asistenciaService.registrarVarios(ids, errores);
        attributes.addFlashAttribute("msg", "Se registro la asistencia de " + registrados + " persona(s)");
        if (!errores.isEmpty()) {
            attributes.addFlashAttribute("error", String.join(" | ", errores));
        }
        return "redirect:/asistencia/asistenciaevento/" + idEvento;
    }

    // ===================== BUSQUEDAS =====================

    @GetMapping("/buscarporevento")
    public String buscarPorEvento(@RequestParam("nombre") String nombre, Model model) {
        model.addAttribute("listaAsistencia", asistenciaService.buscarPorNombreEvento(nombre));
        model.addAttribute("busqueda", "evento contiene \"" + nombre + "\"");
        return "asistencia/listarAsistencia";
    }

    @GetMapping("/buscarporparticipante")
    public String buscarPorParticipante(@RequestParam("nombre") String nombre, Model model) {
        model.addAttribute("listaAsistencia", asistenciaService.buscarPorNombreParticipante(nombre));
        model.addAttribute("busqueda", "participante contiene \"" + nombre + "\"");
        return "asistencia/listarAsistencia";
    }
}

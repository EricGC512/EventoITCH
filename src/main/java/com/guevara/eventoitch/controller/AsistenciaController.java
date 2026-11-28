package com.guevara.eventoitch.controller;

import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.Asistencia;
import com.guevara.eventoitch.model.CodigoQR;
import com.guevara.eventoitch.model.EstadoEvento;
import com.guevara.eventoitch.model.EstadoInscripcion;
import com.guevara.eventoitch.model.Evento;
import com.guevara.eventoitch.model.Inscripcion;
import com.guevara.eventoitch.model.TipoUsuario;
import com.guevara.eventoitch.model.Usuario;
import com.guevara.eventoitch.service.IAgendaService;
import com.guevara.eventoitch.service.IAsistenciaService;
import com.guevara.eventoitch.service.ICodigoQRService;
import com.guevara.eventoitch.service.IEventoService;
import com.guevara.eventoitch.service.IInscripcionService;
import com.guevara.eventoitch.service.IUsuarioService;
import com.guevara.eventoitch.util.Utileria;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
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

    @Autowired
    private IUsuarioService usuarioService;

    // ===================== INICIO DE ASISTENCIA =====================
    // Pagina principal del menu "Asistencia": explica los pasos, muestra primero los eventos que tienen dia HOY
    // (con el boton "Tomar asistencia") y despues todos los eventos del organizador.
    // Abajo estan los registros de entrada con sus busquedas
    @GetMapping("/listarasistencia")
    public String listar(Authentication authentication, Model model) {
        llenarEventos(authentication, model);
        // el organizador solo ve las asistencias de SUS eventos
        model.addAttribute("listaAsistencia", soloLosQuePuedeVer(asistenciaService.buscarTodas(), authentication));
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
    public String validarDesdeQR(@PathVariable("codigo") String codigo, Authentication authentication, Model model) {
        return validar(codigo, authentication, model);
    }

    // La misma validacion, pero con el codigo escrito en el formulario: /asistencia/validar?codigo=3fa9...
    @GetMapping("/validar")
    public String validarDesdeFormulario(@RequestParam("codigo") String codigo, Authentication authentication,
                                         Model model) {
        return validar(codigo, authentication, model);
    }

    private String validar(String codigo, Authentication authentication, Model model) {
        // El organizador solo puede escanear los QR de SUS eventos
        CodigoQR escaneado = codigoQRService.buscarPorCodigo(codigo);
        if (escaneado != null && !eventoService.puedeAdministrar(escaneado.getInscripcion().getEvento(),
                usuarioService.buscarPorUsername(authentication.getName()))) {
            model.addAttribute("error", "Ese código QR es de un evento que no organizas");
            return "asistencia/registrarAsistencia";
        }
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
    public String verAsistenciaDeEvento(@PathVariable("idEvento") Integer idEvento, Authentication authentication,
                                        Model model) {
        Evento evento = eventoService.buscarEventoPorId(idEvento);
        if (evento == null) {
            return "redirect:/evento/listarevento";
        }
        revisarPermiso(evento, authentication);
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

        // Hoy es uno de los dias del evento? (los sabados y domingos no habilitados no cuentan)
        boolean hoyHayEvento = agenda != null && agenda.esDiaDelEvento(hoy);

        // Para el administrador: los dias del evento que ya pasaron (o hoy), para registrar asistencias atrasadas
        List<LocalDate> diasPasados = new LinkedList<LocalDate>();
        if (agenda != null) {
            for (LocalDate dia : agenda.getDiasDelEvento()) {
                if (!dia.isAfter(hoy)) {
                    diasPasados.add(dia);
                }
            }
        }
        model.addAttribute("diasPasados", diasPasados);
        // dias que necesita cada quien para su constancia, segun el porcentaje del evento
        model.addAttribute("diasMinimos", agenda == null ? 0 : evento.diasMinimos(agenda.getTotalDias()));

        model.addAttribute("evento", evento);
        model.addAttribute("agenda", agenda);
        model.addAttribute("inscritos", inscritos);
        model.addAttribute("diasAsistidos", diasAsistidos);
        model.addAttribute("vinoHoy", vinoHoy);
        model.addAttribute("hoyHayEvento", hoyHayEvento);
        // el boton de asistencia manual solo aparece cuando de verdad se puede registrar
        model.addAttribute("registroAbierto", asistenciaService.registroAbierto(evento));
        model.addAttribute("listaAsistencia", asistenciaService.buscarPorEvento(idEvento));
        // Aviso grande de arriba: si la asistencia esta abierta, a que hora abre, si ya cerro...
        model.addAttribute("estadoAsistencia", asistenciaService.describirEstado(evento));
        model.addAttribute("colorEstado", asistenciaService.colorDelEstado(evento));
        return "asistencia/asistenciaEvento";
    }

    // ===================== REGISTRO RAPIDO POR NUMERO DE CONTROL =====================
    // El organizador escribe (o lee con un lector de credenciales) el numero de control y da Enter.
    // Se regresa a la misma pagina, con el cursor listo para el siguiente
    @PostMapping("/marcarpornumero")
    public String marcarPorNumero(@RequestParam("idEvento") Integer idEvento,
                                  @RequestParam("numeroControl") String numeroControl,
                                  Authentication authentication, RedirectAttributes attributes) {
        revisarPermiso(eventoService.buscarEventoPorId(idEvento), authentication);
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
                               Authentication authentication, RedirectAttributes attributes) {
        revisarPermiso(eventoService.buscarEventoPorId(idEvento), authentication);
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

    // ===================== QR DEL EVENTO (lo escanea el participante) =====================
    // El organizador proyecta el QR del evento del dia (/qr/evento/{idEvento}). Cada participante lo escanea
    // con la camara de su celular: se abre esta URL y, como tiene su sesion iniciada, se registra SU asistencia.
    // Si no habia iniciado sesion, Spring Security le pide entrar y despues lo regresa aqui
    @GetMapping("/registrarme/{idEvento}/{codigo}")
    public String registrarme(@PathVariable("idEvento") Integer idEvento, @PathVariable("codigo") String codigo,
                              Authentication authentication, Model model) {
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        Evento evento = eventoService.buscarEventoPorId(idEvento);
        model.addAttribute("evento", evento);
        String error = evento == null ? "El evento no existe" : asistenciaService.registrarConQRDelEvento(idEvento, codigo, yo);
        if (error != null) {
            model.addAttribute("error", error);
        } else {
            Inscripcion inscripcion = inscripcionService.buscarPorEventoYParticipante(idEvento, yo.getId());
            Agenda agenda = agendaService.buscarAgendaDeEvento(idEvento);
            model.addAttribute("diasAsistidos", asistenciaService.contarAsistencias(inscripcion.getId()));
            model.addAttribute("totalDias", agenda.getTotalDias());
            model.addAttribute("diasMinimos", evento.diasMinimos(agenda.getTotalDias()));
            model.addAttribute("msg", "¡Listo! Se registró tu asistencia de hoy");
        }
        return "asistencia/miRegistro";
    }

    // ===================== SOLO EL ADMINISTRADOR =====================
    // Solo el administrador puede cambiar o editar la asistencia (DatabaseWebSecurity)

    // Cambia "asistio" de Si a No (o al reves)
    @GetMapping("/cambiarasistio")
    public String cambiarAsistio(@RequestParam("id") Integer id, @RequestParam("idEvento") Integer idEvento,
                                 RedirectAttributes attributes) {
        String error = asistenciaService.cambiarAsistio(id);
        if (error != null) {
            attributes.addFlashAttribute("error", error);
        } else {
            attributes.addFlashAttribute("msg", "Asistencia actualizada");
        }
        return "redirect:/asistencia/asistenciaevento/" + idEvento;
    }

    @GetMapping("/eliminarasistencia")
    public String eliminarAsistencia(@RequestParam("id") Integer id, @RequestParam("idEvento") Integer idEvento,
                                     RedirectAttributes attributes) {
        asistenciaService.eliminarAsistencia(id);
        attributes.addFlashAttribute("msg", "Registro de asistencia eliminado");
        return "redirect:/asistencia/asistenciaevento/" + idEvento;
    }

    // Registrar la asistencia de un dia que ya paso (por ejemplo, alguien que si vino pero no se registro)
    @PostMapping("/registrardiapasado")
    public String registrarDiaPasado(@RequestParam("idEvento") Integer idEvento,
                                     @RequestParam("numeroControl") String numeroControl,
                                     @RequestParam("dia") @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate dia,
                                     RedirectAttributes attributes) {
        String error = asistenciaService.registrarDiaPasado(idEvento, numeroControl, dia);
        if (error != null) {
            attributes.addFlashAttribute("error", error);
        } else {
            attributes.addFlashAttribute("msg", "Asistencia del " + Utileria.formatoFecha(dia) + " registrada para "
                    + numeroControl.trim());
        }
        return "redirect:/asistencia/asistenciaevento/" + idEvento;
    }

    // ===================== HISTORIAL DE ASISTENCIA (punto 4) =====================

    // El docente busca a sus alumnos por nombre, apellidos o numero de control.
    // URL: /asistencia/estudiantes?nombre=ana  (sin "nombre" solo muestra el buscador)
    @GetMapping("/estudiantes")
    public String buscarEstudiantes(@RequestParam(value = "nombre", required = false) String nombre, Model model) {
        if (nombre != null && !nombre.isBlank()) {
            model.addAttribute("estudiantes", usuarioService.buscarEstudiantes(nombre));
            model.addAttribute("busqueda", nombre.trim());
        }
        return "asistencia/buscarEstudiantes";
    }

    // Historial de asistencias de una persona: cada evento donde esta INSCRITA, cuantos dias fue,
    // cuantos necesita para su constancia y sus entradas.
    //  - Estudiante: solo el suyo (es su "Mis asistencias")
    //  - Docente: el suyo y el de cualquier estudiante
    //  - Organizador y administrador: el de cualquiera
    @GetMapping("/historial/{idUsuario}")
    public String verHistorial(@PathVariable("idUsuario") Integer idUsuario, Authentication authentication, Model model) {
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        Usuario persona = usuarioService.buscarUsuarioPorId(idUsuario);
        if (persona == null) {
            return "redirect:/";
        }
        boolean esPropio = persona.getId().equals(yo.getId());
        boolean permitido = esPropio
                || yo.esTipo(TipoUsuario.ADMINISTRADOR) || yo.esTipo(TipoUsuario.ORGANIZADOR)
                || (yo.esTipo(TipoUsuario.DOCENTE) && persona.esTipo(TipoUsuario.ESTUDIANTE));
        if (!permitido) {
            throw new AccessDeniedException("Solo puedes ver tu propio historial de asistencia");
        }

        List<Inscripcion> inscritas = new LinkedList<Inscripcion>();
        // id de la inscripcion -> horario del evento / dias que fue / dias que necesita para la constancia
        Map<Integer, Agenda> agendas = new HashMap<Integer, Agenda>();
        Map<Integer, Long> diasAsistidos = new HashMap<Integer, Long>();
        Map<Integer, Long> diasMinimos = new HashMap<Integer, Long>();
        for (Inscripcion inscripcion : inscripcionService.buscarPorParticipante(idUsuario)) {
            if (inscripcion.getEstado() != EstadoInscripcion.INSCRITO) {
                continue;
            }
            Agenda agenda = agendaService.buscarAgendaDeEvento(inscripcion.getEvento().getId());
            inscritas.add(inscripcion);
            agendas.put(inscripcion.getId(), agenda);
            diasAsistidos.put(inscripcion.getId(), asistenciaService.contarAsistencias(inscripcion.getId()));
            diasMinimos.put(inscripcion.getId(), agenda == null ? 0 : inscripcion.getEvento().diasMinimos(agenda.getTotalDias()));
        }
        model.addAttribute("persona", persona);
        model.addAttribute("propio", esPropio);
        model.addAttribute("inscritas", inscritas);
        model.addAttribute("agendas", agendas);
        model.addAttribute("diasAsistidos", diasAsistidos);
        model.addAttribute("diasMinimos", diasMinimos);
        model.addAttribute("registros", asistenciaService.buscarPorParticipante(idUsuario));
        return "asistencia/historialAsistencia";
    }

    // ===================== BUSQUEDAS =====================

    @GetMapping("/buscarporevento")
    public String buscarPorEvento(@RequestParam("nombre") String nombre, Authentication authentication, Model model) {
        llenarEventos(authentication, model);
        model.addAttribute("listaAsistencia", soloLosQuePuedeVer(asistenciaService.buscarPorNombreEvento(nombre), authentication));
        model.addAttribute("busqueda", "evento contiene \"" + nombre + "\"");
        return "asistencia/listarAsistencia";
    }

    @GetMapping("/buscarporparticipante")
    public String buscarPorParticipante(@RequestParam("nombre") String nombre, Authentication authentication, Model model) {
        llenarEventos(authentication, model);
        model.addAttribute("listaAsistencia", soloLosQuePuedeVer(asistenciaService.buscarPorNombreParticipante(nombre), authentication));
        model.addAttribute("busqueda", "participante contiene \"" + nombre + "\"");
        return "asistencia/listarAsistencia";
    }

    // ===================== METODOS DE APOYO =====================

    // Eventos que el usuario administra en tres listas: los que tienen dia HOY, los proximos
    // (del mas cercano al mas lejano) y los que ya terminaron o se cancelaron (del mas reciente al mas viejo).
    // Para cada uno: su horario y el aviso del estado de su asistencia (texto y color)
    private void llenarEventos(Authentication authentication, Model model) {
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        LocalDate hoy = LocalDate.now();
        List<Evento> eventosHoy = new LinkedList<Evento>();
        LinkedList<Evento> proximos = new LinkedList<Evento>();
        LinkedList<Evento> terminados = new LinkedList<Evento>();
        // id del evento -> su horario / el aviso de su asistencia / el color del aviso
        Map<Integer, Agenda> agendas = new HashMap<Integer, Agenda>();
        Map<Integer, String> estados = new HashMap<Integer, String>();
        Map<Integer, String> colores = new HashMap<Integer, String>();
        // La agenda ya viene ordenada por fecha de inicio, asi las listas quedan ordenadas
        for (Agenda agenda : agendaService.buscarTodasAgendas()) {
            Evento evento = agenda.getEvento();
            if (agendas.containsKey(evento.getId()) || !eventoService.puedeAdministrar(evento, yo)) {
                continue;
            }
            agendas.put(evento.getId(), agenda);
            estados.put(evento.getId(), asistenciaService.describirEstado(evento));
            colores.put(evento.getId(), asistenciaService.colorDelEstado(evento));
            boolean activo = evento.getEstado() != EstadoEvento.CANCELADO && evento.getEstado() != EstadoEvento.FINALIZADO;
            if (activo && agenda.esDiaDelEvento(hoy)) {
                eventosHoy.add(evento);
            } else if (activo && agenda.getFechaFin().isAfter(hoy)) {
                proximos.add(evento);
            } else {
                terminados.addFirst(evento);   // addFirst: el mas reciente queda arriba
            }
        }
        // Los eventos que todavia no tienen horario en la agenda van al final de los proximos
        for (Evento evento : eventoService.buscarEventosQuePuedeAdministrar(yo)) {
            if (!agendas.containsKey(evento.getId())) {
                estados.put(evento.getId(), asistenciaService.describirEstado(evento));
                colores.put(evento.getId(), "secondary");
                proximos.add(evento);
            }
        }
        model.addAttribute("eventosHoy", eventosHoy);
        model.addAttribute("proximos", proximos);
        model.addAttribute("terminados", terminados);
        model.addAttribute("agendasEvento", agendas);
        model.addAttribute("estados", estados);
        model.addAttribute("colores", colores);
    }

    // El organizador solo puede pasar lista en SUS eventos; si no, "No tienes acceso"
    private void revisarPermiso(Evento evento, Authentication authentication) {
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        if (!eventoService.puedeAdministrar(evento, yo)) {
            throw new AccessDeniedException("Este evento no es tuyo");
        }
    }

    // De una lista de asistencias, deja solo las de eventos que el usuario puede administrar
    private List<Asistencia> soloLosQuePuedeVer(List<Asistencia> lista, Authentication authentication) {
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        List<Asistencia> visibles = new LinkedList<Asistencia>();
        for (Asistencia asistencia : lista) {
            if (eventoService.puedeAdministrar(asistencia.getEvento(), yo)) {
                visibles.add(asistencia);
            }
        }
        return visibles;
    }
}

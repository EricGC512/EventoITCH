package com.guevara.eventoitch.controller;
import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.Categoria;
import com.guevara.eventoitch.model.Espacio;
import com.guevara.eventoitch.model.EstadoEvento;
import com.guevara.eventoitch.model.EstadoInscripcion;
import com.guevara.eventoitch.model.Evento;
import com.guevara.eventoitch.model.TipoUsuario;
import com.guevara.eventoitch.model.Usuario;
import com.guevara.eventoitch.service.IAgendaService;
import com.guevara.eventoitch.service.ICategoriaService;
import com.guevara.eventoitch.service.IClimaService;
import com.guevara.eventoitch.service.IConstanciaService;
import com.guevara.eventoitch.service.IEspacioService;
import com.guevara.eventoitch.service.IEventoService;
import com.guevara.eventoitch.service.IInscripcionService;
import com.guevara.eventoitch.service.IUsuarioService;
import com.guevara.eventoitch.util.Utileria;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.validation.ObjectError;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.LinkedList;
import java.util.List;

// Controlador del modulo de Eventos (el modulo principal).
// Todas sus rutas empiezan con /evento
@Controller
@RequestMapping("/evento")
public class EventoController {

    @Autowired
    private IEventoService eventoService;

    // Los otros servicios los necesitamos para llenar los <select> del formulario
    @Autowired
    private ICategoriaService categoriaService;

    @Autowired
    private IEspacioService espacioService;

    @Autowired
    private IUsuarioService usuarioService;
    // Para mostrar los horarios del evento en su detalle
    @Autowired
    private IAgendaService agendaService;

    // Para avisar a los inscritos cuando el evento cambia y para los contadores del detalle
    @Autowired
    private IInscripcionService inscripcionService;

    @Autowired
    private IConstanciaService constanciaService;

    // Para mostrar el pronostico y la alerta de clima en el detalle
    @Autowired
    private IClimaService climaService;

    // ===================== LISTAR =====================
    // El administrador ve todos los eventos; el organizador, solo los suyos
    @GetMapping("/listarevento")
    public String listar(Authentication authentication, Model model) {
        Usuario yo = usuarioSesion(authentication);
        model.addAttribute("listaEvento", eventoService.buscarEventosQuePuedeAdministrar(yo));
        return "evento/listarEvento";
    }

    // ===================== CREAR =====================
    // URL: /evento/creareventos -> muestra el formulario vacio
    @GetMapping("/creareventos")
    public String mostrarFormularioCrear(Authentication authentication, Model model) {
        Evento evento = new Evento();
        // objetos vacios para que th:field pueda llenar categoria.id, espacio.id y organizador.id;
        // sin ellos Thymeleaf no encuentra donde poner el id elegido en cada <select>
        evento.setCategoria(new Categoria());
        evento.setEspacio(new Espacio());
        evento.setOrganizador(new Usuario());
        // El organizador crea eventos a su nombre (en el formulario su nombre sale fijo)
        Usuario yo = usuarioSesion(authentication);
        if (yo.esTipo(TipoUsuario.ORGANIZADOR)) {
            evento.setOrganizador(yo);
        }
        model.addAttribute("evento", evento);
        agregarCatalogos(model);
        return "evento/formEvento";
    }

    // Recibe el formulario de CREAR y de EDITAR (es el mismo formulario)
    // id vacio -> INSERT | id con valor (campo oculto) -> UPDATE
    @PostMapping("/guardarevento")
    public String guardar(Evento evento, BindingResult result, Model model, Authentication authentication,
                          RedirectAttributes attributes) {
        if (result.hasErrors()) {
            for (ObjectError error : result.getAllErrors()) {
                System.out.println("Ocurrio un error: " + error.getDefaultMessage());
            }
            agregarCatalogos(model);
            return "evento/formEvento";
        }

        // El organizador solo puede editar SUS eventos, y los eventos que crea quedan a su nombre
        Usuario yo = usuarioSesion(authentication);
        if (evento.getId() != null && !eventoService.puedeAdministrar(eventoService.buscarEventoPorId(evento.getId()), yo)) {
            throw new AccessDeniedException("Solo puedes editar tus propios eventos");
        }
        if (yo.esTipo(TipoUsuario.ORGANIZADOR)) {
            evento.setOrganizador(yo);
        }

        // trim() quita los espacios del inicio y del final del titulo (igual que en Categorias y Espacios)
        if (evento.getTitulo() == null || evento.getTitulo().isBlank()) {
            model.addAttribute("error", "El titulo es obligatorio");
            agregarCatalogos(model);
            return "evento/formEvento";
        }
        evento.setTitulo(evento.getTitulo().trim());

        // Al EDITAR guardo como estaba el evento ANTES de cambiarlo (estado y cupo),
        // para saber despues a quien avisar y si entran los de la lista de espera.
        // Se copian a variables porque al guardar, el objeto que viene de la BD se actualiza
        EstadoEvento estadoAnterior = null;
        Integer cupoAnterior = null;
        if (evento.getId() != null) {
            Evento anterior = eventoService.buscarEventoPorId(evento.getId());
            if (anterior != null) {
                estadoAnterior = anterior.getEstado();
                cupoAnterior = anterior.getCupoMaximo();
            }

            // El cupo no puede quedar por debajo de los que ya estan inscritos
            long inscritos = inscripcionService.contarInscritos(evento.getId());
            if (evento.getCupoMaximo() != null && evento.getCupoMaximo() < inscritos) {
                model.addAttribute("error", "Ya hay " + inscritos + " personas inscritas; el cupo no puede ser menor a "
                        + inscritos);
                agregarCatalogos(model);
                return "evento/formEvento";
            }

            // Solo se puede marcar FINALIZADO cuando ya paso el ultimo dia a la hora de fin
            Agenda agenda = agendaService.buscarAgendaDeEvento(evento.getId());
            if (evento.getEstado() == EstadoEvento.FINALIZADO && agenda != null && !agenda.isYaTermino()) {
                model.addAttribute("error", "El evento todavia no termina (termina el " + Utileria.formatoFecha(agenda.getFechaFin())
                        + " a las " + agenda.getHoraFin() + "); no se puede marcar como FINALIZADO");
                agregarCatalogos(model);
                return "evento/formEvento";
            }
        }

        // El servicio regresa null si todo bien, o el texto del error
        String error = eventoService.guardarEvento(evento);
        if (error != null) {
            model.addAttribute("error", error);
            agregarCatalogos(model);
            return "evento/formEvento";
        }

        // Si se cancelo, reprogramo, cambio de lugar o subio el cupo: avisos y lista de espera
        if (estadoAnterior != null) {
            inscripcionService.actualizarPorCambioDeEvento(evento, estadoAnterior, cupoAnterior);
        }

        System.out.println("Evento guardado: " + evento);
        attributes.addFlashAttribute("msg", "Evento guardado correctamente");
        return "redirect:/evento/listarevento";
    }

    // ===================== EDITAR =====================
    @GetMapping("/editarevento/{id}")
    public String mostrarFormularioEditar(@PathVariable("id") Integer id, Authentication authentication, Model model) {
        Evento evento = eventoService.buscarEventoPorId(id);
        if (evento == null) {
            return "redirect:/evento/listarevento";
        }
        revisarPermiso(evento, authentication);
        model.addAttribute("evento", evento);
        agregarCatalogos(model);
        // se reutiliza el mismo formulario de alta, ya con los datos cargados
        return "evento/formEvento";
    }

    // ===================== DETALLE =====================
    @GetMapping("/detalleevento/{id}")
    public String verDetalle(@PathVariable("id") Integer id, Authentication authentication, Model model) {
        Evento evento = eventoService.buscarEventoPorId(id);
        model.addAttribute("evento", evento);
        if (evento != null) {
            revisarPermiso(evento, authentication);
            // El horario del evento y los contadores de inscripciones y constancias
            model.addAttribute("agenda", agendaService.buscarAgendaDeEvento(id));
            model.addAttribute("totalInscritos", inscripcionService.contarInscritos(id));
            model.addAttribute("totalEspera",
                    inscripcionService.buscarPorEventoYEstado(id, EstadoInscripcion.EN_LISTA_ESPERA).size());
            model.addAttribute("totalConstancias", constanciaService.buscarPorEvento(id).size());
            model.addAttribute("totalSolicitudes",
                    inscripcionService.buscarPorEventoYEstado(id, EstadoInscripcion.SOLICITADA).size());
            // Clima (importa en todos los eventos, al aire libre o no)
            model.addAttribute("pronostico", climaService.buscarPorEvento(id));
            model.addAttribute("alertaClima", climaService.tieneAlerta(id));
            // para mostrar el boton "Inscribir participante" solo si todavia se puede
            model.addAttribute("aceptaInscripciones", inscripcionService.aceptaInscripciones(evento));
        }
        return "evento/detalleEvento";
    }

    // ===================== ELIMINAR (borrado REAL) =====================
    // Los eventos no llevan estatus activo/inactivo, por eso aqui si se borra de la BD
    @GetMapping("/eliminarevento")
    public String eliminar(@RequestParam("id") Integer id, Authentication authentication, RedirectAttributes attributes) {
        Evento evento = eventoService.buscarEventoPorId(id);
        if (evento != null) {
            revisarPermiso(evento, authentication);
        }
        System.out.println("El evento eliminado es: " + id);
        try {
            eventoService.eliminarEvento(id);
            attributes.addFlashAttribute("msg", "Evento eliminado correctamente");
        } catch (DataIntegrityViolationException e) {
            // el evento tiene horario o inscripciones (llaves foraneas), asi que MySQL no deja borrarlo
            attributes.addFlashAttribute("error",
                    "No se puede eliminar el evento porque tiene horario en la Agenda o personas inscritas. "
                            + "Si ya no se va a realizar, cambialo a CANCELADO.");
        }
        return "redirect:/evento/listarevento";
    }

    // ===================== BUSQUEDAS =====================
    // Las 3 reutilizan la pagina de la lista, solo cambia la lista que mandamos

    // URL: /evento/buscarporid?id=3
    @GetMapping("/buscarporid")
    public String buscarPorId(@RequestParam("id") Integer id, Authentication authentication, Model model) {
        // findById regresa UN evento (o null); la pagina espera una LISTA
        List<Evento> lista = new LinkedList<Evento>();
        Evento evento = eventoService.buscarEventoPorId(id);
        if (evento != null) {
            lista.add(evento);
        }
        model.addAttribute("listaEvento", soloLosQuePuedeVer(lista, authentication));
        model.addAttribute("busqueda", "ID = " + id);
        return "evento/listarEvento";
    }

    // URL: /evento/buscarpornombre?nombre=torneo
    @GetMapping("/buscarpornombre")
    public String buscarPorNombre(@RequestParam("nombre") String nombre, Authentication authentication, Model model) {
        // El "nombre" del evento es su atributo titulo
        model.addAttribute("listaEvento", soloLosQuePuedeVer(eventoService.buscarEventosPorTitulo(nombre), authentication));
        model.addAttribute("busqueda", "nombre contiene \"" + nombre + "\"");
        return "evento/listarEvento";
    }

    // URL: /evento/buscarporlugar?lugar=sala
    @GetMapping("/buscarporlugar")
    public String buscarPorLugar(@RequestParam("lugar") String lugar, Authentication authentication, Model model) {
        // Busca por el NOMBRE DEL ESPACIO donde se hace el evento
        model.addAttribute("listaEvento", soloLosQuePuedeVer(eventoService.buscarEventosPorLugar(lugar), authentication));
        model.addAttribute("busqueda", "lugar contiene \"" + lugar + "\"");
        return "evento/listarEvento";
    }
    // ===================== METODOS DE APOYO =====================

    // El usuario que inicio sesion
    private Usuario usuarioSesion(Authentication authentication) {
        return usuarioService.buscarPorUsername(authentication.getName());
    }

    // El organizador solo puede ver y manejar SUS eventos; si no, ve la pagina "No tienes acceso"
    private void revisarPermiso(Evento evento, Authentication authentication) {
        if (!eventoService.puedeAdministrar(evento, usuarioSesion(authentication))) {
            throw new AccessDeniedException("Este evento no es tuyo");
        }
    }

    // De una lista de eventos, deja solo los que el usuario puede administrar (para las busquedas)
    private List<Evento> soloLosQuePuedeVer(List<Evento> lista, Authentication authentication) {
        Usuario yo = usuarioSesion(authentication);
        List<Evento> visibles = new LinkedList<Evento>();
        for (Evento evento : lista) {
            if (eventoService.puedeAdministrar(evento, yo)) {
                visibles.add(evento);
            }
        }
        return visibles;
    }

    // Manda a la vista todo lo que necesitan los <select>
    private void agregarCatalogos(Model model) {
        model.addAttribute("categorias", categoriaService.buscarTodasCategoria());
        // Solo espacios activos y DISPONIBLES: no se puede registrar un evento
        // en un lugar eliminado o en mantenimiento
        model.addAttribute("espacios", espacioService.buscarEspaciosDisponibles());
        model.addAttribute("organizadores", usuarioService.buscarOrganizadores());
        model.addAttribute("estados", EstadoEvento.values());
    }
}
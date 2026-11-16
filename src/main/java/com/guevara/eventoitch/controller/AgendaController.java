package com.guevara.eventoitch.controller;

import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.EstadoDisponibilidad;
import com.guevara.eventoitch.model.EstadoEvento;
import com.guevara.eventoitch.model.EstadoInscripcion;
import com.guevara.eventoitch.model.Evento;
import com.guevara.eventoitch.service.IAgendaService;
import com.guevara.eventoitch.service.IEventoService;
import com.guevara.eventoitch.service.IInscripcionService;
import com.guevara.eventoitch.util.Utileria;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.validation.ObjectError;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import org.springframework.format.annotation.DateTimeFormat;
import java.time.LocalDate;
import java.util.LinkedList;
import java.util.List;
import java.time.LocalTime;

// Controlador de la Agenda: los horarios de cada evento.
// Todas sus rutas empiezan con /agenda
@Controller
@RequestMapping("/agenda")
public class AgendaController {

    @Autowired
    private IAgendaService agendaService;

    // Para llenar el <select> de eventos del formulario
    @Autowired
    private IEventoService eventoService;

    // Para avisar a los inscritos si cambia la fecha o la hora del evento
    @Autowired
    private IInscripcionService inscripcionService;

    // ===================== LISTAR =====================
    @GetMapping("/listaragenda")
    public String listar(Model model) {
        model.addAttribute("listaAgenda", agendaService.buscarTodasAgendas());
        return "agenda/listarAgenda";
    }

    // ===================== CREAR =====================
    // URL: /agenda/crearagenda
    //  - desde Agenda: se elige el evento (solo los que todavia no tienen horario)
    //  - ?idEvento=3 (boton del detalle del evento): el EVENTO queda fijo y al guardar se regresa al evento
    @GetMapping("/crearagenda")
    public String mostrarFormularioCrear(@RequestParam(value = "idEvento", required = false) Integer idEvento,
                                         Model model) {
        Agenda agenda = new Agenda();
        // objeto vacio para que th:field pueda llenar evento.id
        // (el espacio no se pide: el servicio le pone el espacio del evento)
        Evento evento = new Evento();
        evento.setId(idEvento);
        agenda.setEvento(evento);
        model.addAttribute("agenda", agenda);
        if (idEvento != null) {
            model.addAttribute("eventoFijo", eventoService.buscarEventoPorId(idEvento));
            model.addAttribute("volver", "evento");
        }
        agregarCatalogos(model);
        return "agenda/formAgenda";
    }

    // Recibe el formulario de CREAR y de EDITAR (es el mismo formulario)
    // id vacio -> INSERT | id con valor (campo oculto) -> UPDATE
    // "volver" (campo oculto) = "evento" cuando se llego desde el detalle del evento
    @PostMapping("/guardaragenda")
    public String guardar(Agenda agenda, BindingResult result, Model model,
                          @RequestParam(value = "volver", required = false) String volver,
                          RedirectAttributes attributes) {
        if (result.hasErrors()) {
            for (ObjectError error : result.getAllErrors()) {
                System.out.println("Ocurrio un error: " + error.getDefaultMessage());
            }
            agregarCatalogosConEventoFijo(model, agenda, volver);
            return "agenda/formAgenda";
        }

        // Al EDITAR guardo las fechas y horas de ANTES, para saber si cambiaron.
        // (se copian a variables porque al guardar, el objeto que viene de la BD se actualiza)
        String horarioAnterior = null;
        if (agenda.getId() != null) {
            Agenda original = agendaService.buscarAgendaPorId(agenda.getId());
            if (original != null) {
                horarioAnterior = original.getFechaInicio() + " " + original.getFechaFin() + " "
                        + original.getHoraInicio() + " " + original.getHoraFin();
            }
        }

        // El servicio valida evento, espacio, fechas, horas y TRASLAPE
        String error = agendaService.guardarAgenda(agenda);
        if (error != null) {
            model.addAttribute("error", error);
            agregarCatalogosConEventoFijo(model, agenda, volver);
            return "agenda/formAgenda";
        }

        // Si cambio la fecha o la hora, se avisa a los inscritos y a la lista de espera
        String horarioNuevo = agenda.getFechaInicio() + " " + agenda.getFechaFin() + " "
                + agenda.getHoraInicio() + " " + agenda.getHoraFin();
        if (horarioAnterior != null && !horarioAnterior.equals(horarioNuevo)) {
            inscripcionService.avisarCambioDeHorario(agenda.getEvento(), agenda);
        }

        System.out.println("Agenda guardada: " + agenda);
        attributes.addFlashAttribute("msg", "Horario guardado correctamente");
        // Se regresa a la pagina de donde se vino
        if ("evento".equals(volver)) {
            return "redirect:/evento/detalleevento/" + agenda.getEvento().getId();
        }
        return "redirect:/agenda/listaragenda";
    }

    // ===================== EDITAR =====================
    // Al editar, el evento NO se cambia (el horario es de ese evento): se muestra fijo.
    // Opcional: ?volver=evento cuando se llega desde el detalle del evento
    @GetMapping("/editaragenda/{id}")
    public String mostrarFormularioEditar(@PathVariable("id") Integer id,
                                          @RequestParam(value = "volver", required = false) String volver,
                                          Model model) {
        Agenda agenda = agendaService.buscarAgendaPorId(id);
        if (agenda == null) {
            return "redirect:/agenda/listaragenda";
        }
        model.addAttribute("agenda", agenda);
        model.addAttribute("eventoFijo", agenda.getEvento());
        model.addAttribute("volver", volver);
        agregarCatalogos(model);
        // se reutiliza el mismo formulario de alta, ya con los datos cargados
        return "agenda/formAgenda";
    }

    // ===================== DETALLE =====================
    @GetMapping("/detalleagenda/{id}")
    public String verDetalle(@PathVariable("id") Integer id, Model model) {
        model.addAttribute("agenda", agendaService.buscarAgendaPorId(id));
        return "agenda/detalleAgenda";
    }

    // ===================== ELIMINAR (borrado REAL) =====================
    @GetMapping("/eliminaragenda")
    public String eliminar(@RequestParam("id") Integer id, RedirectAttributes attributes) {
        // Si el evento ya tiene personas inscritas o en lista de espera, su horario no se borra:
        // se quedarian registradas a un evento sin fecha. En ese caso se edita el horario
        Agenda agenda = agendaService.buscarAgendaPorId(id);
        if (agenda != null) {
            Integer idEvento = agenda.getEvento().getId();
            if (inscripcionService.contarInscritos(idEvento) > 0
                    || !inscripcionService.buscarPorEventoYEstado(idEvento, EstadoInscripcion.EN_LISTA_ESPERA).isEmpty()) {
                attributes.addFlashAttribute("error", "No se puede eliminar el horario de "
                        + agenda.getEvento().getTitulo() + " porque ya tiene personas inscritas. "
                        + "Si cambio la fecha, edita el horario; si ya no se hara, cancela el evento.");
                return "redirect:/agenda/listaragenda";
            }
        }
        agendaService.eliminarAgenda(id);
        System.out.println("Agenda eliminada: " + id);
        attributes.addFlashAttribute("msg", "Horario eliminado correctamente");
        return "redirect:/agenda/listaragenda";
    }
    // ===================== BUSQUEDAS =====================
    // Las 6 reutilizan la pagina de la lista, solo cambia la lista que mandamos.
    // @DateTimeFormat en el parametro le dice a Spring como convertir el texto
    // que manda el navegador ("2026-11-03" o "10:00") a LocalDate / LocalTime

    // 1) Fecha especifica -> /agenda/buscarporfecha?fecha=2026-11-03
    @GetMapping("/buscarporfecha")
    public String buscarPorFecha(@RequestParam("fecha") @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate fecha,
                                 Model model) {
        model.addAttribute("listaAgenda", agendaService.buscarPorFecha(fecha));
        model.addAttribute("busqueda", "fecha = " + Utileria.formatoFecha(fecha));
        return "agenda/listarAgenda";
    }

    // 2) Rango de fechas -> /agenda/buscarporrangofechas?fechaInicio=...&fechaFin=...
    @GetMapping("/buscarporrangofechas")
    public String buscarPorRangoFechas(
            @RequestParam("fechaInicio") @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate fechaInicio,
            @RequestParam("fechaFin") @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate fechaFin,
            Model model) {
        // Si las escribieron al reves (fin antes que inicio), las intercambiamos
        if (fechaFin.isBefore(fechaInicio)) {
            LocalDate temporal = fechaInicio;
            fechaInicio = fechaFin;
            fechaFin = temporal;
        }
        model.addAttribute("listaAgenda", agendaService.buscarPorRangoFechas(fechaInicio, fechaFin));
        model.addAttribute("busqueda", "fechas del " + Utileria.formatoFecha(fechaInicio) + " al " + Utileria.formatoFecha(fechaFin));
        return "agenda/listarAgenda";
    }

    // 3) Hora -> /agenda/buscarporhora?hora=11:00
    //    Muestra los horarios que estan ocurriendo a esa hora
    @GetMapping("/buscarporhora")
    public String buscarPorHora(@RequestParam("hora") @DateTimeFormat(pattern = "HH:mm") LocalTime hora,
                                Model model) {
        model.addAttribute("listaAgenda", agendaService.buscarPorHora(hora));
        model.addAttribute("busqueda", "horarios en curso a las " + hora);
        return "agenda/listarAgenda";
    }

    // 4) Rango de horas -> /agenda/buscarporrangohoras?horaDesde=09:00&horaHasta=13:00
    //    Muestra los horarios que EMPIEZAN dentro de ese rango
    @GetMapping("/buscarporrangohoras")
    public String buscarPorRangoHoras(
            @RequestParam("horaDesde") @DateTimeFormat(pattern = "HH:mm") LocalTime horaDesde,
            @RequestParam("horaHasta") @DateTimeFormat(pattern = "HH:mm") LocalTime horaHasta,
            Model model) {
        // Igual que con las fechas: si vienen al reves, se intercambian
        if (horaHasta.isBefore(horaDesde)) {
            LocalTime temporal = horaDesde;
            horaDesde = horaHasta;
            horaHasta = temporal;
        }
        model.addAttribute("listaAgenda", agendaService.buscarPorRangoHoras(horaDesde, horaHasta));
        model.addAttribute("busqueda", "horarios que inician entre " + horaDesde + " y " + horaHasta);
        return "agenda/listarAgenda";
    }

    // 5) Nombre del evento -> /agenda/buscarporevento?nombre=torneo
    @GetMapping("/buscarporevento")
    public String buscarPorEvento(@RequestParam("nombre") String nombre, Model model) {
        model.addAttribute("listaAgenda", agendaService.buscarPorNombreEvento(nombre));
        model.addAttribute("busqueda", "evento contiene \"" + nombre + "\"");
        return "agenda/listarAgenda";
    }

    // 6) Espacio -> /agenda/buscarporespacio?nombre=sala
    @GetMapping("/buscarporespacio")
    public String buscarPorEspacio(@RequestParam("nombre") String nombre, Model model) {
        model.addAttribute("listaAgenda", agendaService.buscarPorEspacio(nombre));
        model.addAttribute("busqueda", "espacio contiene \"" + nombre + "\"");
        return "agenda/listarAgenda";
    }
    // ===================== METODO DE APOYO =====================
    // Manda los eventos y los estados (OCUPADO / DISPONIBLE) para los <select>
    // Para el <select> de eventos solo se mandan los que todavia NO tienen horario
    // (cada evento tiene uno) y que no estan cancelados ni finalizados
    private void agregarCatalogos(Model model) {
        List<Evento> sinHorario = new LinkedList<Evento>();
        for (Evento evento : eventoService.buscarTodosEventos()) {
            if (evento.getEstado() == EstadoEvento.CANCELADO || evento.getEstado() == EstadoEvento.FINALIZADO) {
                continue;
            }
            if (agendaService.buscarAgendaDeEvento(evento.getId()) == null) {
                sinHorario.add(evento);
            }
        }
        model.addAttribute("eventos", sinHorario);
        model.addAttribute("estados", EstadoDisponibilidad.values());
    }

    // Cuando el formulario regresa con un error: si el evento venia fijo (al editar o desde el detalle
    // del evento), se vuelve a mostrar fijo y se conserva a donde regresar
    private void agregarCatalogosConEventoFijo(Model model, Agenda agenda, String volver) {
        if ((agenda.getId() != null || "evento".equals(volver))
                && agenda.getEvento() != null && agenda.getEvento().getId() != null) {
            model.addAttribute("eventoFijo", eventoService.buscarEventoPorId(agenda.getEvento().getId()));
        }
        model.addAttribute("volver", volver);
        agregarCatalogos(model);
    }
}

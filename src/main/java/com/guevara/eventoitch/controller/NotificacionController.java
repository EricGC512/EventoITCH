package com.guevara.eventoitch.controller;

import com.guevara.eventoitch.service.INotificacionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

// Controlador de Notificaciones (avisos dentro del sistema).
// Todas sus rutas empiezan con /notificacion
@Controller
@RequestMapping("/notificacion")
public class NotificacionController {

    @Autowired
    private INotificacionService notificacionService;

    // ===================== LISTAR =====================
    @GetMapping("/listarnotificacion")
    public String listar(Model model) {
        model.addAttribute("listaNotificacion", notificacionService.buscarTodas());
        return "notificacion/listarNotificacion";
    }

    // ===================== MARCAR COMO LEIDA =====================
    // Si viene idUsuario, se regresa al panel de esa persona; si no, a la lista general
    @GetMapping("/marcarleida")
    public String marcarLeida(@RequestParam("id") Integer id,
                              @RequestParam(value = "idUsuario", required = false) Integer idUsuario) {
        notificacionService.marcarLeida(id);
        if (idUsuario != null) {
            return "redirect:/participante/panelparticipante/" + idUsuario;
        }
        return "redirect:/notificacion/listarnotificacion";
    }

    @GetMapping("/marcartodasleidas")
    public String marcarTodasLeidas(@RequestParam("idUsuario") Integer idUsuario) {
        notificacionService.marcarTodasLeidas(idUsuario);
        return "redirect:/participante/panelparticipante/" + idUsuario;
    }

    // ===================== BUSQUEDAS =====================

    @GetMapping("/buscarporparticipante")
    public String buscarPorParticipante(@RequestParam("nombre") String nombre, Model model) {
        model.addAttribute("listaNotificacion", notificacionService.buscarPorNombreUsuario(nombre));
        model.addAttribute("busqueda", "participante contiene \"" + nombre + "\"");
        return "notificacion/listarNotificacion";
    }

    @GetMapping("/buscarportitulo")
    public String buscarPorTitulo(@RequestParam("titulo") String titulo, Model model) {
        model.addAttribute("listaNotificacion", notificacionService.buscarPorTitulo(titulo));
        model.addAttribute("busqueda", "titulo contiene \"" + titulo + "\"");
        return "notificacion/listarNotificacion";
    }
}

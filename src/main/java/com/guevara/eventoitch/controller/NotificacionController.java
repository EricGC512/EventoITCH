package com.guevara.eventoitch.controller;

import com.guevara.eventoitch.model.Notificacion;
import com.guevara.eventoitch.model.TipoUsuario;
import com.guevara.eventoitch.model.Usuario;
import com.guevara.eventoitch.service.INotificacionService;
import com.guevara.eventoitch.service.IUsuarioService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.LinkedList;
import java.util.List;

// Controlador de Notificaciones (avisos dentro del sistema).
// Todas sus rutas empiezan con /notificacion
@Controller
@RequestMapping("/notificacion")
public class NotificacionController {

    @Autowired
    private INotificacionService notificacionService;

    @Autowired
    private IUsuarioService usuarioService;

    // ===================== LISTAR =====================
    // Punto 5: cada quien ve SUS notificaciones; el administrador ve las de todos
    @GetMapping("/listarnotificacion")
    public String listar(Authentication authentication, Model model) {
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        if (yo.esTipo(TipoUsuario.ADMINISTRADOR)) {
            model.addAttribute("listaNotificacion", notificacionService.buscarTodas());
        } else {
            model.addAttribute("listaNotificacion", notificacionService.buscarPorUsuario(yo.getId()));
        }
        return "notificacion/listarNotificacion";
    }

    // ===================== MARCAR COMO LEIDA =====================
    // Si viene idUsuario, se regresa al panel de esa persona; si no, a la lista general
    @GetMapping("/marcarleida")
    public String marcarLeida(@RequestParam("id") Integer id,
                              @RequestParam(value = "idUsuario", required = false) Integer idUsuario,
                              Authentication authentication) {
        // Solo se marcan como leidas las notificaciones PROPIAS (ni el administrador marca las de otros)
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        Notificacion notificacion = notificacionService.buscarPorId(id);
        if (notificacion == null || !notificacion.getUsuario().getId().equals(yo.getId())) {
            throw new AccessDeniedException("Solo puedes marcar tus propias notificaciones");
        }
        notificacionService.marcarLeida(id);
        if (idUsuario != null) {
            return "redirect:/participante/panelparticipante/" + idUsuario;
        }
        return "redirect:/notificacion/listarnotificacion";
    }

    // Marca como leidas TODAS mis notificaciones
    @GetMapping("/marcartodasleidas")
    public String marcarTodasLeidas(Authentication authentication) {
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        notificacionService.marcarTodasLeidas(yo.getId());
        return "redirect:/notificacion/listarnotificacion";
    }

    // ===================== BUSQUEDAS =====================

    @GetMapping("/buscarporparticipante")
    public String buscarPorParticipante(@RequestParam("nombre") String nombre, Authentication authentication, Model model) {
        model.addAttribute("listaNotificacion", soloLasMias(notificacionService.buscarPorNombreUsuario(nombre), authentication));
        model.addAttribute("busqueda", "participante contiene \"" + nombre + "\"");
        return "notificacion/listarNotificacion";
    }

    @GetMapping("/buscarportitulo")
    public String buscarPorTitulo(@RequestParam("titulo") String titulo, Authentication authentication, Model model) {
        model.addAttribute("listaNotificacion", soloLasMias(notificacionService.buscarPorTitulo(titulo), authentication));
        model.addAttribute("busqueda", "titulo contiene \"" + titulo + "\"");
        return "notificacion/listarNotificacion";
    }

    // En las busquedas: el administrador ve todas; los demas, solo las suyas
    private List<Notificacion> soloLasMias(List<Notificacion> lista, Authentication authentication) {
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        if (yo.esTipo(TipoUsuario.ADMINISTRADOR)) {
            return lista;
        }
        List<Notificacion> mias = new LinkedList<Notificacion>();
        for (Notificacion notificacion : lista) {
            if (notificacion.getUsuario().getId().equals(yo.getId())) {
                mias.add(notificacion);
            }
        }
        return mias;
    }
}

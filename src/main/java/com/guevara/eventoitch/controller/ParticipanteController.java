package com.guevara.eventoitch.controller;

import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.Inscripcion;
import com.guevara.eventoitch.model.Usuario;
import com.guevara.eventoitch.service.IAgendaService;
import com.guevara.eventoitch.service.IConstanciaService;
import com.guevara.eventoitch.service.IInscripcionService;
import com.guevara.eventoitch.service.INotificacionService;
import com.guevara.eventoitch.service.IUsuarioService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

// Como todavia no hay inicio de sesion, cada participante tiene su "panel":
// una pagina con sus inscripciones, sus QR, sus constancias y sus avisos.
// Todas sus rutas empiezan con /participante
@Controller
@RequestMapping("/participante")
public class ParticipanteController {

    @Autowired
    private IUsuarioService usuarioService;

    @Autowired
    private IInscripcionService inscripcionService;

    @Autowired
    private IAgendaService agendaService;

    @Autowired
    private IConstanciaService constanciaService;

    @Autowired
    private INotificacionService notificacionService;

    // ===================== LISTAR =====================
    @GetMapping("/listarparticipante")
    public String listar(Model model) {
        List<Usuario> lista = usuarioService.buscarParticipantes();
        model.addAttribute("listaParticipante", lista);
        model.addAttribute("sinLeer", contarSinLeer(lista));
        return "participante/listarParticipante";
    }

    // URL: /participante/buscarpornombre?nombre=ana  (busca en nombre, apellidos y numero de control)
    @GetMapping("/buscarpornombre")
    public String buscarPorNombre(@RequestParam("nombre") String nombre, Model model) {
        List<Usuario> lista = usuarioService.buscarParticipantes(nombre);
        model.addAttribute("listaParticipante", lista);
        model.addAttribute("sinLeer", contarSinLeer(lista));
        model.addAttribute("busqueda", "nombre, apellidos o numero de control contiene \"" + nombre + "\"");
        return "participante/listarParticipante";
    }

    // ===================== PANEL =====================
    @GetMapping("/panelparticipante/{id}")
    public String verPanel(@PathVariable("id") Integer id, Model model) {
        Usuario usuario = usuarioService.buscarUsuarioPorId(id);
        if (usuario == null) {
            return "redirect:/participante/listarparticipante";
        }
        List<Inscripcion> inscripciones = inscripcionService.buscarPorParticipante(id);

        // id de la inscripcion -> posicion en la lista de espera / horario del evento
        Map<Integer, Integer> posiciones = new HashMap<Integer, Integer>();
        Map<Integer, Agenda> agendas = new HashMap<Integer, Agenda>();
        Map<Integer, Boolean> bajas = new HashMap<Integer, Boolean>();
        for (Inscripcion inscripcion : inscripciones) {
            posiciones.put(inscripcion.getId(), inscripcionService.posicionEnListaEspera(inscripcion));
            agendas.put(inscripcion.getId(), agendaService.buscarAgendaDeEvento(inscripcion.getEvento().getId()));
            // si todavia se puede dar de baja (inscrito o en espera, y el evento no ha empezado)
            bajas.put(inscripcion.getId(), inscripcionService.sePuedeDarDeBaja(inscripcion));
        }

        model.addAttribute("usuario", usuario);
        model.addAttribute("inscripciones", inscripciones);
        model.addAttribute("posiciones", posiciones);
        model.addAttribute("agendas", agendas);
        model.addAttribute("bajas", bajas);
        model.addAttribute("constancias", constanciaService.buscarPorParticipante(id));
        model.addAttribute("notificaciones", notificacionService.buscarPorUsuario(id));
        model.addAttribute("sinLeerUsuario", notificacionService.contarSinLeer(id));
        return "participante/panelParticipante";
    }

    // id del usuario -> cuantos avisos tiene sin leer
    private Map<Integer, Long> contarSinLeer(List<Usuario> lista) {
        Map<Integer, Long> sinLeer = new HashMap<Integer, Long>();
        for (Usuario usuario : lista) {
            sinLeer.put(usuario.getId(), notificacionService.contarSinLeer(usuario.getId()));
        }
        return sinLeer;
    }
}

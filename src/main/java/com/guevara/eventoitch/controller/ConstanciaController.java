package com.guevara.eventoitch.controller;

import com.guevara.eventoitch.model.Constancia;
import com.guevara.eventoitch.model.EstadoInscripcion;
import com.guevara.eventoitch.model.Usuario;
import com.guevara.eventoitch.service.IConstanciaService;
import com.guevara.eventoitch.service.IEventoService;
import com.guevara.eventoitch.service.IInscripcionService;
import com.guevara.eventoitch.service.IUsuarioService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.LinkedList;
import java.util.List;

// Controlador de Constancias (PDF con OpenPDF). Todas sus rutas empiezan con /constancia
@Controller
@RequestMapping("/constancia")
public class ConstanciaController {

    @Autowired
    private IConstanciaService constanciaService;

    @Autowired
    private IInscripcionService inscripcionService;

    @Autowired
    private IEventoService eventoService;

    @Autowired
    private IUsuarioService usuarioService;

    // ===================== LISTAR =====================
    @GetMapping("/listarconstancia")
    public String listar(Authentication authentication, Model model) {
        // el organizador solo ve las constancias de SUS eventos
        model.addAttribute("listaConstancia", soloLasQuePuedeVer(constanciaService.buscarTodas(), authentication));
        return "constancia/listarConstancia";
    }

    // ===================== GENERAR =====================
    // Boton "Generar constancias" del detalle de un evento FINALIZADO
    // URL: /constancia/generarconstancias?idEvento=3
    @GetMapping("/generarconstancias")
    public String generar(@RequestParam("idEvento") Integer idEvento, Authentication authentication,
                          RedirectAttributes attributes) {
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        if (!eventoService.puedeAdministrar(eventoService.buscarEventoPorId(idEvento), yo)) {
            throw new AccessDeniedException("Este evento no es tuyo");
        }
        String error = constanciaService.revisarSiSePuedenGenerar(idEvento);
        if (error != null) {
            attributes.addFlashAttribute("error", error);
            return "redirect:/evento/detalleevento/" + idEvento;
        }

        List<Constancia> nuevas = constanciaService.generarConstanciasDeEvento(idEvento);
        // Cuantos inscritos hay y cuantos ya tienen constancia (los que faltan no asistieron todos los dias)
        long inscritos = inscripcionService.buscarPorEventoYEstado(idEvento, EstadoInscripcion.INSCRITO).size();
        long conConstancia = constanciaService.buscarPorEvento(idEvento).size();
        attributes.addFlashAttribute("msg", "Constancias nuevas: " + nuevas.size() + ". Ya tienen constancia "
                + conConstancia + " de " + inscritos + " inscritos. Sin la asistencia minima: "
                + (inscritos - conConstancia) + ".");
        return "redirect:/evento/detalleevento/" + idEvento;
    }

    // ===================== DESCARGAR =====================
    // Regresa el PDF guardado en la carpeta de constancias.
    // La descarga el dueño de la constancia, el organizador del evento o el administrador
    @GetMapping("/descargarconstancia/{id}")
    public ResponseEntity<byte[]> descargar(@PathVariable("id") Integer id, Authentication authentication) {
        Constancia constancia = constanciaService.buscarPorId(id);
        if (constancia == null) {
            return ResponseEntity.notFound().build();
        }
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        if (!constancia.getEstudiante().getId().equals(yo.getId())
                && !eventoService.puedeAdministrar(constancia.getEvento(), yo)) {
            throw new AccessDeniedException("Esa constancia no es tuya");
        }
        byte[] pdf = constanciaService.obtenerPdf(constancia);
        if (pdf == null) {
            return ResponseEntity.notFound().build();
        }
        // "attachment" hace que el navegador descargue el archivo en lugar de abrirlo
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION,
                        "attachment; filename=\"" + constancia.getUrlDocumentoPDF() + "\"")
                .contentType(MediaType.APPLICATION_PDF)
                .body(pdf);
    }

    // ===================== BUSQUEDAS =====================

    @GetMapping("/buscarporfolio")
    public String buscarPorFolio(@RequestParam("folio") String folio, Authentication authentication, Model model) {
        model.addAttribute("listaConstancia", soloLasQuePuedeVer(constanciaService.buscarPorFolio(folio), authentication));
        model.addAttribute("busqueda", "folio contiene \"" + folio + "\"");
        return "constancia/listarConstancia";
    }

    @GetMapping("/buscarporparticipante")
    public String buscarPorParticipante(@RequestParam("nombre") String nombre, Authentication authentication, Model model) {
        model.addAttribute("listaConstancia", soloLasQuePuedeVer(constanciaService.buscarPorNombreParticipante(nombre), authentication));
        model.addAttribute("busqueda", "participante contiene \"" + nombre + "\"");
        return "constancia/listarConstancia";
    }

    @GetMapping("/buscarporevento")
    public String buscarPorEvento(@RequestParam("nombre") String nombre, Authentication authentication, Model model) {
        model.addAttribute("listaConstancia", soloLasQuePuedeVer(constanciaService.buscarPorNombreEvento(nombre), authentication));
        model.addAttribute("busqueda", "evento contiene \"" + nombre + "\"");
        return "constancia/listarConstancia";
    }

    // De una lista de constancias, deja solo las de eventos que el usuario puede administrar
    private List<Constancia> soloLasQuePuedeVer(List<Constancia> lista, Authentication authentication) {
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        List<Constancia> visibles = new LinkedList<Constancia>();
        for (Constancia constancia : lista) {
            if (eventoService.puedeAdministrar(constancia.getEvento(), yo)) {
                visibles.add(constancia);
            }
        }
        return visibles;
    }
}

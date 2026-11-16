package com.guevara.eventoitch.controller;

import com.guevara.eventoitch.model.Constancia;
import com.guevara.eventoitch.model.EstadoInscripcion;
import com.guevara.eventoitch.service.IConstanciaService;
import com.guevara.eventoitch.service.IInscripcionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.List;

// Controlador de Constancias (PDF con OpenPDF). Todas sus rutas empiezan con /constancia
@Controller
@RequestMapping("/constancia")
public class ConstanciaController {

    @Autowired
    private IConstanciaService constanciaService;

    @Autowired
    private IInscripcionService inscripcionService;

    // ===================== LISTAR =====================
    @GetMapping("/listarconstancia")
    public String listar(Model model) {
        model.addAttribute("listaConstancia", constanciaService.buscarTodas());
        return "constancia/listarConstancia";
    }

    // ===================== GENERAR =====================
    // Boton "Generar constancias" del detalle de un evento FINALIZADO
    // URL: /constancia/generarconstancias?idEvento=3
    @GetMapping("/generarconstancias")
    public String generar(@RequestParam("idEvento") Integer idEvento, RedirectAttributes attributes) {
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
                + conConstancia + " de " + inscritos + " inscritos. Sin asistencia completa: "
                + (inscritos - conConstancia) + ".");
        return "redirect:/evento/detalleevento/" + idEvento;
    }

    // ===================== DESCARGAR =====================
    // Regresa el PDF guardado en la carpeta de constancias
    @GetMapping("/descargarconstancia/{id}")
    public ResponseEntity<byte[]> descargar(@PathVariable("id") Integer id) {
        Constancia constancia = constanciaService.buscarPorId(id);
        if (constancia == null) {
            return ResponseEntity.notFound().build();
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
    public String buscarPorFolio(@RequestParam("folio") String folio, Model model) {
        model.addAttribute("listaConstancia", constanciaService.buscarPorFolio(folio));
        model.addAttribute("busqueda", "folio contiene \"" + folio + "\"");
        return "constancia/listarConstancia";
    }

    @GetMapping("/buscarporparticipante")
    public String buscarPorParticipante(@RequestParam("nombre") String nombre, Model model) {
        model.addAttribute("listaConstancia", constanciaService.buscarPorNombreParticipante(nombre));
        model.addAttribute("busqueda", "participante contiene \"" + nombre + "\"");
        return "constancia/listarConstancia";
    }

    @GetMapping("/buscarporevento")
    public String buscarPorEvento(@RequestParam("nombre") String nombre, Model model) {
        model.addAttribute("listaConstancia", constanciaService.buscarPorNombreEvento(nombre));
        model.addAttribute("busqueda", "evento contiene \"" + nombre + "\"");
        return "constancia/listarConstancia";
    }
}

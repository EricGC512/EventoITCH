package com.guevara.eventoitch.controller;

import com.guevara.eventoitch.model.Reporte;
import com.guevara.eventoitch.model.TipoReporte;
import com.guevara.eventoitch.model.TipoUsuario;
import com.guevara.eventoitch.model.Usuario;
import com.guevara.eventoitch.service.IReporteService;
import com.guevara.eventoitch.service.IUsuarioService;
import com.guevara.eventoitch.util.GeneradorPdf;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.time.LocalDate;

// Modulo 13: Reportes. Organizador (de sus eventos) y administrador (de todos).
// Todas sus rutas empiezan con /reporte
@Controller
@RequestMapping("/reporte")
public class ReporteController {

    @Autowired
    private IReporteService reporteService;

    @Autowired
    private IUsuarioService usuarioService;

    // Formulario para generar un reporte y la lista de los que ya se generaron
    @GetMapping("/listarreporte")
    public String listar(Authentication authentication, Model model) {
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        model.addAttribute("listaReporte", reporteService.buscarReportesDe(yo));
        model.addAttribute("tipos", TipoReporte.values());
        // Por defecto, el mes actual: del dia 1 al ultimo dia del mes
        LocalDate hoy = LocalDate.now();
        model.addAttribute("desde", hoy.withDayOfMonth(1));
        model.addAttribute("hasta", hoy.withDayOfMonth(hoy.lengthOfMonth()));
        return "reporte/listarReporte";
    }

    @PostMapping("/generar")
    public String generar(@RequestParam("tipo") TipoReporte tipo,
                          @RequestParam("desde") @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate desde,
                          @RequestParam("hasta") @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate hasta,
                          Authentication authentication) {
        // Si las escribieron al reves, se intercambian (igual que en las busquedas de la Agenda)
        if (hasta.isBefore(desde)) {
            LocalDate temporal = desde;
            desde = hasta;
            hasta = temporal;
        }
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        Reporte reporte = reporteService.generar(tipo, desde, hasta, yo);
        return "redirect:/reporte/verreporte/" + reporte.getId();
    }

    @GetMapping("/verreporte/{id}")
    public String ver(@PathVariable("id") Integer id, Authentication authentication, Model model) {
        model.addAttribute("reporte", revisarPermiso(id, authentication));
        return "reporte/verReporte";
    }

    // Descarga el reporte en PDF (OpenPDF, como las constancias)
    @GetMapping("/pdfreporte/{id}")
    public ResponseEntity<byte[]> descargarPdf(@PathVariable("id") Integer id, Authentication authentication) {
        Reporte reporte = revisarPermiso(id, authentication);
        byte[] pdf = GeneradorPdf.generarReporte(reporte);
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"Reporte-" + reporte.getId() + ".pdf\"")
                .contentType(MediaType.APPLICATION_PDF)
                .body(pdf);
    }

    // El administrador ve todos los reportes; el organizador solo los que el genero
    private Reporte revisarPermiso(Integer id, Authentication authentication) {
        Usuario yo = usuarioService.buscarPorUsername(authentication.getName());
        Reporte reporte = reporteService.buscarPorId(id);
        if (reporte == null || (!yo.esTipo(TipoUsuario.ADMINISTRADOR) && !reporte.getUsuario().getId().equals(yo.getId()))) {
            throw new AccessDeniedException("Ese reporte no es tuyo");
        }
        return reporte;
    }
}

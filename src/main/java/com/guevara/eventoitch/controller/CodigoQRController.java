package com.guevara.eventoitch.controller;

import com.guevara.eventoitch.model.Inscripcion;
import com.guevara.eventoitch.service.IAgendaService;
import com.guevara.eventoitch.service.ICodigoQRService;
import com.guevara.eventoitch.service.IInscripcionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;

import java.time.LocalDate;

// Controlador de los codigos QR. Todas sus rutas empiezan con /qr
@Controller
@RequestMapping("/qr")
public class CodigoQRController {

    @Autowired
    private ICodigoQRService codigoQRService;

    @Autowired
    private IInscripcionService inscripcionService;

    @Autowired
    private IAgendaService agendaService;

    // Muestra los QR de una inscripcion, uno por cada dia del evento.
    // Los que todavia no existen se generan al abrir esta pagina
    // URL: /qr/codigosinscripcion/5
    @GetMapping("/codigosinscripcion/{idInscripcion}")
    public String verCodigos(@PathVariable("idInscripcion") Integer idInscripcion, Model model) {
        Inscripcion inscripcion = inscripcionService.buscarPorId(idInscripcion);
        if (inscripcion == null) {
            return "redirect:/inscripcion/listarinscripcion";
        }
        model.addAttribute("inscripcion", inscripcion);
        model.addAttribute("agenda", agendaService.buscarAgendaDeEvento(inscripcion.getEvento().getId()));
        model.addAttribute("codigos", codigoQRService.obtenerCodigosDeInscripcion(inscripcion));
        // Para marcar en la pagina cual es el QR de hoy
        model.addAttribute("hoy", LocalDate.now());
        return "qr/codigosQR";
    }
}

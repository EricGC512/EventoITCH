package com.guevara.eventoitch.controller;

import com.guevara.eventoitch.service.IInscripcionService;
import com.guevara.eventoitch.service.INotificacionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;

// @ControllerAdvice se aplica a todos los controladores: el metodo de abajo se ejecuta
// antes de mostrar cualquier pagina, asi no hay que repetirlo en cada controlador
@ControllerAdvice
public class RevisionAdvice {

    @Autowired
    private IInscripcionService inscripcionService;

    @Autowired
    private INotificacionService notificacionService;

    // 1) Revisa los eventos: los que ya empezaron dejan SIN_CUPO a su lista de espera
    //    y los que empiezan en menos de 24 horas mandan su recordatorio.
    // 2) Deja en el Model cuantos avisos hay sin leer ("notificacionesSinLeer")
    //    para que el menu (fragments/menu.html) lo muestre en la campana
    @ModelAttribute("notificacionesSinLeer")
    public long revisarEventos() {
        inscripcionService.revisarEventos();
        return notificacionService.contarSinLeerTotal();
    }
}

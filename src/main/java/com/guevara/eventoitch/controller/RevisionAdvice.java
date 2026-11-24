package com.guevara.eventoitch.controller;

import com.guevara.eventoitch.model.Usuario;
import com.guevara.eventoitch.service.IClimaService;
import com.guevara.eventoitch.service.IInscripcionService;
import com.guevara.eventoitch.service.INotificacionService;
import com.guevara.eventoitch.service.IUsuarioService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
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

    @Autowired
    private IClimaService climaService;

    @Autowired
    private IUsuarioService usuarioService;

    // 1) Revisa los eventos: los que ya empezaron dejan SIN_CUPO a su lista de espera
    //    y los que empiezan en menos de 24 horas mandan su recordatorio.
    // 2) Una vez al dia revisa el clima de los eventos al aire libre (microservicio de clima).
    // 3) Deja en el Model cuantos avisos sin leer tiene el usuario que inicio sesion
    //    ("notificacionesSinLeer") para que el menu (fragments/menu.html) lo muestre en la campana
    @ModelAttribute("notificacionesSinLeer")
    public long revisarEventos(Authentication authentication) {
        inscripcionService.revisarEventos();
        climaService.revisarClimaDelDia();
        if (authentication == null) {
            return 0;
        }
        Usuario usuario = usuarioService.buscarPorUsername(authentication.getName());
        return usuario == null ? 0 : notificacionService.contarSinLeer(usuario.getId());
    }
}

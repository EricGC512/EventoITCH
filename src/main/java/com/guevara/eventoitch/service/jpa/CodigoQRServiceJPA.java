package com.guevara.eventoitch.service.jpa;

import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.CodigoQR;
import com.guevara.eventoitch.model.EstadoInscripcion;
import com.guevara.eventoitch.model.Inscripcion;
import com.guevara.eventoitch.repositorio.CodigoQRRepository;
import com.guevara.eventoitch.service.IAgendaService;
import com.guevara.eventoitch.service.ICodigoQRService;
import com.guevara.eventoitch.util.GeneradorQR;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.LinkedList;
import java.util.List;

@Service
public class CodigoQRServiceJPA implements ICodigoQRService {

    @Autowired
    private CodigoQRRepository repoCodigoQR;

    @Autowired
    private IAgendaService agendaService;

    // Direccion del sistema (application.properties). Va dentro del QR para que,
    // al escanearlo con la camara del celular, se abra la pagina que registra la asistencia
    @Value("${eventoitch.url.base}")
    private String urlBase;

    @Override
    public List<CodigoQR> obtenerCodigosDeInscripcion(Inscripcion inscripcion) {
        List<CodigoQR> codigos = new LinkedList<CodigoQR>();

        // Solo quien tiene lugar (INSCRITO) recibe codigos QR
        if (inscripcion.getEstado() != EstadoInscripcion.INSCRITO) {
            return codigos;
        }
        Agenda agenda = agendaService.buscarAgendaDeEvento(inscripcion.getEvento().getId());
        if (agenda == null) {
            return codigos;
        }

        // Recorro los dias del evento, del primero al ultimo.
        // plusDays(1) = el dia siguiente
        LocalDate dia = agenda.getFechaInicio();
        while (!dia.isAfter(agenda.getFechaFin())) {
            CodigoQR codigo = repoCodigoQR.findByInscripcionIdAndFechaValida(inscripcion.getId(), dia);
            LocalDateTime vence = LocalDateTime.of(dia, agenda.getHoraFin());

            if (codigo == null) {
                // Ese dia todavia no tiene QR: lo genero
                codigo = new CodigoQR();
                codigo.setInscripcion(inscripcion);
                codigo.setFechaValida(dia);
                codigo.setCodigoHash(GeneradorQR.generarCodigoHash(inscripcion.getId(), dia.toString()));
                // Dentro del QR va la URL completa, por ejemplo http://localhost:8080/asistencia/validar/3fa9...
                codigo.setQrImagenBase64(GeneradorQR.generarImagenBase64(
                        urlBase + "/asistencia/validar/" + codigo.getCodigoHash()));
                codigo.setFechaGeneracion(LocalDateTime.now());
                codigo.setFechaExpiracion(vence);
                codigo.setFueUsado(false);
                repoCodigoQR.save(codigo);
                System.out.println("QR generado: " + codigo);
            } else {
                // El QR ya existia. Se vuelve a dibujar con la direccion ACTUAL de application.properties:
                // si se cambio localhost por la IP de la computadora, la imagen nueva ya lleva esa IP
                // (el codigo cifrado no cambia, solo la direccion que va dentro de la imagen)
                String imagen = GeneradorQR.generarImagenBase64(urlBase + "/asistencia/validar/" + codigo.getCodigoHash());
                boolean cambio = false;
                if (imagen != null && !imagen.equals(codigo.getQrImagenBase64())) {
                    codigo.setQrImagenBase64(imagen);
                    cambio = true;
                }
                // Si cambiaron la hora de fin en la agenda, el QR vence a la hora nueva
                if (!vence.equals(codigo.getFechaExpiracion())) {
                    codigo.setFechaExpiracion(vence);
                    cambio = true;
                }
                if (cambio) {
                    repoCodigoQR.save(codigo);
                }
            }
            codigos.add(codigo);
            dia = dia.plusDays(1);
        }
        return codigos;
    }

    @Override
    public CodigoQR buscarPorCodigo(String codigoHash) {
        return repoCodigoQR.findByCodigoHash(codigoHash.trim());
    }

    @Override
    public CodigoQR buscarPorInscripcionYDia(Integer idInscripcion, LocalDate dia) {
        return repoCodigoQR.findByInscripcionIdAndFechaValida(idInscripcion, dia);
    }

    @Override
    public void guardar(CodigoQR codigoQR) {
        repoCodigoQR.save(codigoQR);
    }
}

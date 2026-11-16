package com.guevara.eventoitch.service;

import com.guevara.eventoitch.model.CodigoQR;
import com.guevara.eventoitch.model.Inscripcion;

import java.time.LocalDate;
import java.util.List;

// Codigos QR de acceso (uno por dia); lo implementa CodigoQRServiceJPA
public interface ICodigoQRService {

    // Regresa los QR de una inscripcion, uno por cada dia del evento.
    // Si el QR de algun dia todavia no existe, lo genera en ese momento
    List<CodigoQR> obtenerCodigosDeInscripcion(Inscripcion inscripcion);

    // El QR que se escaneo (o null si el codigo no existe)
    CodigoQR buscarPorCodigo(String codigoHash);

    // El QR de una inscripcion para un dia (o null)
    CodigoQR buscarPorInscripcionYDia(Integer idInscripcion, LocalDate dia);

    void guardar(CodigoQR codigoQR);
}

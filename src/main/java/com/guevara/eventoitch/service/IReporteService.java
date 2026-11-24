package com.guevara.eventoitch.service;

import com.guevara.eventoitch.model.Reporte;
import com.guevara.eventoitch.model.TipoReporte;
import com.guevara.eventoitch.model.Usuario;

import java.time.LocalDate;
import java.util.List;

// Modulo 13: reportes con metricas de asistencia y participacion; lo implementa ReporteServiceJPA
public interface IReporteService {

    // Reportes que puede ver el usuario: el administrador todos, el organizador los que el genero
    List<Reporte> buscarReportesDe(Usuario usuario);

    Reporte buscarPorId(Integer id);

    // Genera un reporte con los eventos que tienen algun dia entre "desde" y "hasta" y lo guarda.
    // El organizador solo incluye SUS eventos; el administrador, todos
    Reporte generar(TipoReporte tipo, LocalDate desde, LocalDate hasta, Usuario usuario);
}

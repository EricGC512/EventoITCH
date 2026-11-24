package com.guevara.climaservicio.service;

import com.guevara.climaservicio.model.Pronostico;

import java.time.LocalDate;
import java.util.List;

// Lo que hace el microservicio; lo implementa PronosticoServiceOpenMeteo
public interface IPronosticoService {

    // Pronostico de cada dia entre fechaInicio y fechaFin para ese lugar.
    // Solo hay pronostico de hoy a 15 dias despues: los dias fuera de ese rango no se regresan
    List<Pronostico> consultar(Double latitud, Double longitud, LocalDate fechaInicio, LocalDate fechaFin);
}

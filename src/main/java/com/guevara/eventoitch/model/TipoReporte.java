package com.guevara.eventoitch.model;

// Los 4 reportes que se pueden generar en el modulo de Reportes
public enum TipoReporte {
    ASISTENCIA_POR_EVENTO,            // inscritos, asistencias y constancias de cada evento
    PARTICIPACION_POR_CATEGORIA,      // cuantos eventos y participantes tuvo cada categoria
    EVENTOS_POR_ESTADO,               // cuantos eventos hay PROGRAMADOS, CANCELADOS, FINALIZADOS...
    PARTICIPACION_POR_TIPO_USUARIO    // cuantos estudiantes, docentes e invitados participaron
}

package com.guevara.eventoitch.model;

// Un enum es una lista CERRADA de valores posibles.
// Un usuario solo puede ser de uno de estos 5 tipos; no se puede escribir otra cosa.
// ORGANIZADOR se usa para elegir quien organiza cada evento, y
// ESTUDIANTE, DOCENTE e INVITADO son los que se pueden inscribir a los eventos
public enum TipoUsuario {
    ESTUDIANTE,
    DOCENTE,
    ADMINISTRADOR,
    ORGANIZADOR,
    INVITADO
}

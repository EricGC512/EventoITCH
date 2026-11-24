package com.guevara.eventoitch.model;

// Estados de una solicitud para ser organizador
public enum EstadoSolicitud {
    PENDIENTE,   // el administrador todavia no la revisa
    ACEPTADA,    // el administrador la acepto: el usuario ya es ORGANIZADOR
    RECHAZADA    // el administrador la rechazo (puede volver a solicitar)
}

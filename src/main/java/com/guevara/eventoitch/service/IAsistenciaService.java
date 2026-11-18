package com.guevara.eventoitch.service;

import com.guevara.eventoitch.model.Asistencia;
import com.guevara.eventoitch.model.Evento;

import java.time.LocalDate;
import java.util.List;

// Registro de asistencia (con QR o manual); lo implementa AsistenciaServiceJPA
public interface IAsistenciaService {

    // Todas, las mas nuevas primero
    List<Asistencia> buscarTodas();

    List<Asistencia> buscarPorEvento(Integer idEvento);

    List<Asistencia> buscarPorInscripcion(Integer idInscripcion);

    // Cuantos dias ha asistido una inscripcion
    long contarAsistencias(Integer idInscripcion);

    // true si la inscripcion ya tiene asistencia ese dia
    boolean asistioElDia(Integer idInscripcion, LocalDate dia);

    // true si en este momento se puede registrar asistencia en el evento:
    // no esta cancelado ni finalizado, hoy es uno de sus dias y la hora esta entre
    // 30 minutos antes del inicio y la hora de fin (para mostrar u ocultar el boton manual)
    boolean registroAbierto(Evento evento);

    // Registra la asistencia con el codigo de un QR. Regresa null si todo bien o el texto del error
    String registrarConQR(String codigoHash);

    // El organizador marca la asistencia a mano. Regresa null si todo bien o el texto del error
    String registrarManual(Integer idInscripcion);

    // Registro rapido: se escribe el numero de control de la persona. Regresa null si todo bien o el error
    String registrarPorNumeroControl(Integer idEvento, String numeroControl);

    // Pase de lista: registra a todos los seleccionados de una vez. Regresa cuantos se registraron;
    // los que no se pudieron registrar se agregan a la lista "errores" con su motivo
    int registrarVarios(List<Integer> idsInscripcion, List<String> errores);

    // ---- Busquedas ----
    List<Asistencia> buscarPorNombreEvento(String titulo);

    List<Asistencia> buscarPorNombreParticipante(String nombre);
}

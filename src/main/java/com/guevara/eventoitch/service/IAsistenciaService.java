package com.guevara.eventoitch.service;

import com.guevara.eventoitch.model.Asistencia;
import com.guevara.eventoitch.model.Evento;
import com.guevara.eventoitch.model.Usuario;

import java.time.LocalDate;
import java.util.List;

// Registro de asistencia (con QR o manual); lo implementa AsistenciaServiceJPA
public interface IAsistenciaService {

    // Todas, las mas nuevas primero
    List<Asistencia> buscarTodas();

    List<Asistencia> buscarPorEvento(Integer idEvento);

    List<Asistencia> buscarPorInscripcion(Integer idInscripcion);

    Asistencia buscarPorId(Integer id);

    // Historial de asistencias de una persona, las mas nuevas primero (punto 4)
    List<Asistencia> buscarPorParticipante(Integer idUsuario);

    // Cuantos dias ha asistido una inscripcion (solo cuentan los registros con asistio = true)
    long contarAsistencias(Integer idInscripcion);

    // true si la inscripcion ya tiene asistencia ese dia (con asistio = true)
    boolean asistioElDia(Integer idInscripcion, LocalDate dia);

    // true si en este momento se puede registrar asistencia en el evento:
    // no esta cancelado ni finalizado, hoy es uno de sus dias y la hora esta entre
    // 30 minutos antes del inicio y la hora de fin (para mostrar u ocultar el boton manual)
    boolean registroAbierto(Evento evento);

    // Explica con palabras como esta la asistencia del evento en este momento, por ejemplo
    // "Hoy es el día 2 de 4. La asistencia está ABIERTA hasta las 12:00." (para las paginas de asistencia)
    String describirEstado(Evento evento);

    // Color de Bootstrap para ese aviso: success (abierta), warning (hoy hay evento pero todavia no abre)
    // o secondary (cerrada, no hay evento hoy o ya termino)
    String colorDelEstado(Evento evento);

    // Registra la asistencia con el codigo de un QR PERSONAL (lo escanea el organizador).
    // Regresa null si todo bien o el texto del error
    String registrarConQR(String codigoHash);

    // Opcion B: el participante escanea con su celular el QR DEL EVENTO que proyecta el organizador.
    // Se registra la asistencia de quien tiene la sesion iniciada. Regresa null si todo bien o el error
    String registrarConQRDelEvento(Integer idEvento, String codigo, Usuario usuario);

    // El organizador marca la asistencia a mano. Regresa null si todo bien o el texto del error
    String registrarManual(Integer idInscripcion);

    // Registro rapido: se escribe el numero de control de la persona. Regresa null si todo bien o el error
    String registrarPorNumeroControl(Integer idEvento, String numeroControl);

    // Pase de lista: registra a todos los seleccionados de una vez. Regresa cuantos se registraron;
    // los que no se pudieron registrar se agregan a la lista "errores" con su motivo
    int registrarVarios(List<Integer> idsInscripcion, List<String> errores);

    // ===================== SOLO EL ADMINISTRADOR =====================

    // Cambia "asistio" de si a no (o al reves). Regresa null si todo bien o el error
    String cambiarAsistio(Integer idAsistencia);

    // Elimina un registro de asistencia (borrado real)
    void eliminarAsistencia(Integer idAsistencia);

    // Registra la asistencia de un dia que ya paso (o de hoy), por numero de control.
    // El dia tiene que ser uno de los dias del evento. Regresa null si todo bien o el error
    String registrarDiaPasado(Integer idEvento, String numeroControl, LocalDate dia);

    // ---- Busquedas ----
    List<Asistencia> buscarPorNombreEvento(String titulo);

    List<Asistencia> buscarPorNombreParticipante(String nombre);
}

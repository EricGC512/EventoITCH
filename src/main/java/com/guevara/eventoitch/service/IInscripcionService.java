package com.guevara.eventoitch.service;

import com.guevara.eventoitch.model.Agenda;
import com.guevara.eventoitch.model.EstadoEvento;
import com.guevara.eventoitch.model.EstadoInscripcion;
import com.guevara.eventoitch.model.Evento;
import com.guevara.eventoitch.model.Inscripcion;

import java.util.List;

// Inscripciones, cupo y lista de espera; lo implementa InscripcionServiceJPA
public interface IInscripcionService {

    // Todas, de la mas vieja a la mas nueva
    List<Inscripcion> buscarTodas();

    Inscripcion buscarPorId(Integer id);

    // Todas las de un evento (cualquier estado), en orden de llegada
    List<Inscripcion> buscarPorEvento(Integer idEvento);

    // Las de un evento en cierto estado, en orden de llegada
    List<Inscripcion> buscarPorEventoYEstado(Integer idEvento, EstadoInscripcion estado);

    // Las de una persona (para su panel)
    List<Inscripcion> buscarPorParticipante(Integer idUsuario);

    // La inscripcion de una persona a un evento, o null
    Inscripcion buscarPorEventoYParticipante(Integer idEvento, Integer idUsuario);

    // La inscripcion de un evento por el numero de control de la persona, o null
    Inscripcion buscarPorEventoYNumeroControl(Integer idEvento, String numeroControl);

    // Cuantos lugares del cupo estan ocupados (inscripciones INSCRITO)
    long contarInscritos(Integer idEvento);

    // Lugar en la lista de espera (1 = el siguiente en entrar). 0 si no esta en espera
    int posicionEnListaEspera(Inscripcion inscripcion);

    // true si el evento todavia recibe inscripciones: no esta cancelado ni finalizado,
    // ya tiene horario y todavia no empieza (para mostrar u ocultar los botones de Inscribir)
    boolean aceptaInscripciones(Evento evento);

    // true si la inscripcion todavia se puede dar de baja: esta INSCRITO o EN_LISTA_ESPERA
    // y el evento no ha empezado (para mostrar u ocultar los botones de Dar de baja)
    boolean sePuedeDarDeBaja(Inscripcion inscripcion);

    // true si la persona ya esta INSCRITA o EN_LISTA_ESPERA en el evento
    boolean estaRegistrado(Integer idEvento, Integer idUsuario);

    // Inscribe a una persona. Regresa null si todo bien o el texto del error.
    // Queda INSCRITO si hay cupo o EN_LISTA_ESPERA si ya no
    String inscribir(Integer idEvento, Integer idUsuario);

    // Da de baja una inscripcion. Si liberaba un lugar, entra el primero de la lista de espera.
    // Regresa null si todo bien o el texto del error
    String cancelar(Integer idInscripcion);

    // Despues de editar un evento: avisa si se cancelo, reprogramo o cambio de lugar,
    // y si subio el cupo hace entrar a los de la lista de espera
    void actualizarPorCambioDeEvento(Evento evento, EstadoEvento estadoAnterior, Integer cupoAnterior);

    // Avisa a los inscritos y a los de la lista de espera que cambio la fecha u hora del evento
    void avisarCambioDeHorario(Evento evento, Agenda agenda);

    // Revisa todos los eventos: si ya empezaron, los que siguen en espera quedan SIN_CUPO;
    // si empiezan en menos de 24 horas, manda el recordatorio a los inscritos
    void revisarEventos();

    // ---- Busquedas ----
    List<Inscripcion> buscarPorNombreEvento(String titulo);

    List<Inscripcion> buscarPorNombreParticipante(String nombre);
}

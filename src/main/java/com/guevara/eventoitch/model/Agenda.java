package com.guevara.eventoitch.model;

import jakarta.persistence.*;
import org.springframework.format.annotation.DateTimeFormat;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.temporal.ChronoUnit;

// El horario de un evento: de que dia a que dia, de que hora a que hora y en que espacio.
// Cada evento tiene UN solo registro en la agenda. Si dura varios dias, el horario se repite
// todos los dias (por ejemplo, del 10 al 13 de diciembre, de 10:00 a 14:00) y el resto del dia
// el espacio queda libre. Tabla "agenda"
@Entity
@Table(name = "agenda")
public class Agenda {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    // Muchas agendas -> un evento (aunque la regla es que cada evento tenga solo una)
    @ManyToOne
    @JoinColumn(name = "idEvento")
    private Evento evento;

    // Muchas agendas -> un espacio. Siempre es el mismo espacio que tiene el evento
    @ManyToOne
    @JoinColumn(name = "idEspacio")
    private Espacio espacio;

    // Primer y ultimo dia del evento. El input type="date" del HTML las manda como "2026-12-10"
    // y @DateTimeFormat le dice a Spring como convertirlas a LocalDate
    @DateTimeFormat(pattern = "yyyy-MM-dd")
    private LocalDate fechaInicio;

    @DateTimeFormat(pattern = "yyyy-MM-dd")
    private LocalDate fechaFin;

    // Horario de cada dia. El input type="time" del HTML lo manda como "10:00"
    @DateTimeFormat(pattern = "HH:mm")
    private LocalTime horaInicio;

    @DateTimeFormat(pattern = "HH:mm")
    private LocalTime horaFin;

    // OCUPADO aparta el espacio y DISPONIBLE lo libera.
    // Todo horario nuevo nace OCUPADO
    @Enumerated(EnumType.STRING)
    private EstadoDisponibilidad estadoDisponibilidad = EstadoDisponibilidad.OCUPADO;

    // ===================== METODOS DE APOYO =====================
    // No son columnas de la tabla: se calculan con los datos de arriba.
    // Thymeleaf tambien los puede usar, por ejemplo ${agenda.totalDias}

    // Cuantos dias dura el evento. Del 10 al 13 son 4 dias (por eso el + 1)
    public long getTotalDias() {
        if (fechaInicio == null || fechaFin == null) {
            return 0;
        }
        return ChronoUnit.DAYS.between(fechaInicio, fechaFin) + 1;
    }

    // Momento exacto en que empieza el evento (primer dia + hora de inicio)
    public LocalDateTime getMomentoInicio() {
        return LocalDateTime.of(fechaInicio, horaInicio);
    }

    // Momento exacto en que termina el evento (ultimo dia + hora de fin)
    public LocalDateTime getMomentoFin() {
        return LocalDateTime.of(fechaFin, horaFin);
    }

    // true si el evento ya empezo (ya paso su primer dia a la hora de inicio)
    public boolean isYaInicio() {
        return !LocalDateTime.now().isBefore(getMomentoInicio());
    }

    // true si el evento ya termino (ya paso su ultimo dia a la hora de fin)
    public boolean isYaTermino() {
        return !LocalDateTime.now().isBefore(getMomentoFin());
    }

    // true si este horario choca con otro: los dias se enciman Y las horas tambien.
    // Del 10 al 13 de 10:00 a 14:00 y del 12 al 15 de 13:00 a 16:00 SI chocan (12 y 13 de 13:00 a 14:00).
    // Del 10 al 13 de 10:00 a 14:00 y del 10 al 13 de 16:00 a 18:00 NO chocan
    public boolean chocaCon(Agenda otra) {
        boolean diasSeEnciman = !fechaInicio.isAfter(otra.getFechaFin()) && !fechaFin.isBefore(otra.getFechaInicio());
        boolean horasSeEnciman = horaInicio.isBefore(otra.getHoraFin()) && horaFin.isAfter(otra.getHoraInicio());
        return diasSeEnciman && horasSeEnciman;
    }

    // ===================== GETTERS Y SETTERS =====================

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Evento getEvento() {
        return evento;
    }

    public void setEvento(Evento evento) {
        this.evento = evento;
    }

    public Espacio getEspacio() {
        return espacio;
    }

    public void setEspacio(Espacio espacio) {
        this.espacio = espacio;
    }

    public LocalDate getFechaInicio() {
        return fechaInicio;
    }

    public void setFechaInicio(LocalDate fechaInicio) {
        this.fechaInicio = fechaInicio;
    }

    public LocalDate getFechaFin() {
        return fechaFin;
    }

    public void setFechaFin(LocalDate fechaFin) {
        this.fechaFin = fechaFin;
    }

    public LocalTime getHoraInicio() {
        return horaInicio;
    }

    public void setHoraInicio(LocalTime horaInicio) {
        this.horaInicio = horaInicio;
    }

    public LocalTime getHoraFin() {
        return horaFin;
    }

    public void setHoraFin(LocalTime horaFin) {
        this.horaFin = horaFin;
    }

    public EstadoDisponibilidad getEstadoDisponibilidad() {
        return estadoDisponibilidad;
    }

    public void setEstadoDisponibilidad(EstadoDisponibilidad estadoDisponibilidad) {
        this.estadoDisponibilidad = estadoDisponibilidad;
    }

    // Para imprimir el horario en la consola.
    // Del evento y del espacio solo pongo el id para que no salga un texto enorme
    @Override
    public String toString() {
        return "Agenda [id=" + id + ", evento=" + (evento != null ? evento.getId() : null)
                + ", espacio=" + (espacio != null ? espacio.getId() : null)
                + ", fechaInicio=" + fechaInicio + ", fechaFin=" + fechaFin
                + ", horaInicio=" + horaInicio + ", horaFin=" + horaFin
                + ", estadoDisponibilidad=" + estadoDisponibilidad + "]";
    }
}

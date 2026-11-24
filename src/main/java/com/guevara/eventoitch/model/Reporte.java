package com.guevara.eventoitch.model;

import jakarta.persistence.*;

import java.time.LocalDateTime;
import java.util.LinkedList;
import java.util.List;

// Un reporte generado: el tipo, los filtros que se usaron y el resumen de datos.
// Se guarda para poder volver a verlo o descargarlo en PDF despues. Tabla "reporte"
@Entity
@Table(name = "reporte")
public class Reporte {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Enumerated(EnumType.STRING)
    private TipoReporte tipoReporte;

    // Los filtros con palabras, por ejemplo "Del 01/11/2026 al 30/11/2026"
    private String parametrosFiltro;

    private LocalDateTime fechaGeneracion;

    // La tabla del reporte guardada como texto: un renglon por linea y las columnas separadas con "|".
    // La primera linea son los encabezados. @Lob porque puede ser un texto largo
    @Lob
    private String datosResumen;

    // Quien lo genero (el organizador solo ve los suyos; el administrador, todos)
    @ManyToOne
    @JoinColumn(name = "idUsuario")
    private Usuario usuario;

    // ===================== METODOS DE APOYO =====================
    // Separan el texto de datosResumen para mostrarlo como tabla en la pagina y en el PDF.
    // split(SALTO) parte el texto en renglones y split(SEPARADOR) parte cada renglon en columnas
    // (la barra | se escribe "\\|" porque split usa expresiones regulares y ahi | tiene otro significado)
    private static final String SALTO = "\n";
    private static final String SEPARADOR = "\\|";

    // Primera linea: los encabezados de la tabla
    public String[] getEncabezados() {
        return datosResumen.split(SALTO)[0].split(SEPARADOR);
    }

    // Las demas lineas: los renglones de la tabla
    public List<String[]> getFilas() {
        List<String[]> filas = new LinkedList<String[]>();
        String[] lineas = datosResumen.split(SALTO);
        for (int i = 1; i < lineas.length; i++) {
            filas.add(lineas[i].split(SEPARADOR));
        }
        return filas;
    }

    // ===================== GETTERS Y SETTERS =====================

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public TipoReporte getTipoReporte() {
        return tipoReporte;
    }

    public void setTipoReporte(TipoReporte tipoReporte) {
        this.tipoReporte = tipoReporte;
    }

    public String getParametrosFiltro() {
        return parametrosFiltro;
    }

    public void setParametrosFiltro(String parametrosFiltro) {
        this.parametrosFiltro = parametrosFiltro;
    }

    public LocalDateTime getFechaGeneracion() {
        return fechaGeneracion;
    }

    public void setFechaGeneracion(LocalDateTime fechaGeneracion) {
        this.fechaGeneracion = fechaGeneracion;
    }

    public String getDatosResumen() {
        return datosResumen;
    }

    public void setDatosResumen(String datosResumen) {
        this.datosResumen = datosResumen;
    }

    public Usuario getUsuario() {
        return usuario;
    }

    public void setUsuario(Usuario usuario) {
        this.usuario = usuario;
    }

    @Override
    public String toString() {
        return "Reporte [id=" + id + ", tipoReporte=" + tipoReporte + ", parametrosFiltro=" + parametrosFiltro
                + ", fechaGeneracion=" + fechaGeneracion + ", usuario=" + (usuario != null ? usuario.getId() : null) + "]";
    }
}

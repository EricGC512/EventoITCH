package com.guevara.eventoitch.model;

import jakarta.persistence.*;

// Es la entidad principal del sistema: un evento del instituto.
// Se guarda en la tabla "evento" y se relaciona con categoria, espacio y usuario
@Entity
@Table(name = "evento")
public class Evento {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    // El nombre del evento; en el proyecto se le llama "titulo"
    private String titulo;

    private String descripcion;

    // ===================== RELACIONES =====================

    // Muchos eventos -> una categoria.
    // @JoinColumn crea en la tabla evento la columna "idCategoria",
    // que es LLAVE FORANEA hacia categoria(id)
    @ManyToOne
    @JoinColumn(name = "idCategoria")
    private Categoria categoria;

    // Muchos eventos -> un espacio. Columna: idEspacio
    @ManyToOne
    @JoinColumn(name = "idEspacio")
    private Espacio espacio;

    // Muchos eventos -> un organizador (que es un Usuario). Columna: idOrganizador
    @ManyToOne
    @JoinColumn(name = "idOrganizador")
    private Usuario organizador;

    // ======================================================

    // Cuantas personas se pueden inscribir como maximo
    private Integer cupoMaximo;

    // No se captura en el formulario: el servicio lo copia del espacio elegido
    private Boolean esAlAireLibre;

    // Todo evento nuevo nace PROGRAMADO; despues se cambia al editarlo
    @Enumerated(EnumType.STRING)
    private EstadoEvento estado = EstadoEvento.PROGRAMADO;

    // ===================== GETTERS Y SETTERS =====================

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getTitulo() {
        return titulo;
    }

    public void setTitulo(String titulo) {
        this.titulo = titulo;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        this.descripcion = descripcion;
    }

    public Categoria getCategoria() {
        return categoria;
    }

    public void setCategoria(Categoria categoria) {
        this.categoria = categoria;
    }

    public Espacio getEspacio() {
        return espacio;
    }

    public void setEspacio(Espacio espacio) {
        this.espacio = espacio;
    }

    public Usuario getOrganizador() {
        return organizador;
    }

    public void setOrganizador(Usuario organizador) {
        this.organizador = organizador;
    }

    public Integer getCupoMaximo() {
        return cupoMaximo;
    }

    public void setCupoMaximo(Integer cupoMaximo) {
        this.cupoMaximo = cupoMaximo;
    }

    public Boolean getEsAlAireLibre() {
        return esAlAireLibre;
    }

    public void setEsAlAireLibre(Boolean esAlAireLibre) {
        this.esAlAireLibre = esAlAireLibre;
    }

    public EstadoEvento getEstado() {
        return estado;
    }

    public void setEstado(EstadoEvento estado) {
        this.estado = estado;
    }

    // Para imprimir el evento en la consola
    @Override
    public String toString() {
        return "Evento [id=" + id + ", titulo=" + titulo + ", descripcion=" + descripcion
                + ", categoria=" + categoria + ", espacio=" + espacio
                + ", organizador=" + organizador + ", cupoMaximo=" + cupoMaximo
                + ", esAlAireLibre=" + esAlAireLibre + ", estado=" + estado + "]";
    }
}
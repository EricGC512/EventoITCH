package com.guevara.eventoitch.model;
import jakarta.persistence.*;

// Por ahora el usuario solo se usa para elegir al organizador de un evento;
// las pantallas de usuarios llegan con el modulo 1.
// @Entity: le dice a JPA que esta clase representa una TABLA de la base de datos
@Entity
// @Table: nombre que tendra la tabla en MySQL
@Table(name = "usuario")
public class Usuario {

    // @Id: este atributo es la llave primaria (PRIMARY KEY)
    @Id
    // IDENTITY: MySQL genera el id solo, con AUTO_INCREMENT (1, 2, 3...)
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    private String nombre;
    private String apellidos;

    // Para estudiantes guarda el numero de control y para docentes el RFC
    private String numeroControl;

    private String email;
    private String telefono;

    // Nombre del archivo de la foto. Si no se asigna ninguna, usa la imagen por defecto
    private String fotografia = "noImagen.jpg";

    // @Enumerated(EnumType.STRING): guarda en la BD el TEXTO del enum ("ESTUDIANTE")
    // y no su posicion (0, 1, 2...)
    @Enumerated(EnumType.STRING)
    private TipoUsuario tipoUsuario;

    // Borrado logico: 1 = activo, 0 = inactivo. Todo registro nuevo nace activo
    private Integer estatus = 1;

    // ===================== GETTERS Y SETTERS =====================

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getApellidos() {
        return apellidos;
    }

    public void setApellidos(String apellidos) {
        this.apellidos = apellidos;
    }

    public String getNumeroControl() {
        return numeroControl;
    }

    public void setNumeroControl(String numeroControl) {
        this.numeroControl = numeroControl;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getTelefono() {
        return telefono;
    }

    public void setTelefono(String telefono) {
        this.telefono = telefono;
    }

    public String getFotografia() {
        return fotografia;
    }

    public void setFotografia(String fotografia) {
        this.fotografia = fotografia;
    }

    public TipoUsuario getTipoUsuario() {
        return tipoUsuario;
    }

    public void setTipoUsuario(TipoUsuario tipoUsuario) {
        this.tipoUsuario = tipoUsuario;
    }

    public Integer getEstatus() {
        return estatus;
    }

    public void setEstatus(Integer estatus) {
        this.estatus = estatus;
    }

    // toString: sirve para imprimir el objeto en consola con System.out.println
    @Override
    public String toString() {
        return "Usuario [id=" + id + ", nombre=" + nombre + ", apellidos=" + apellidos
                + ", numeroControl=" + numeroControl + ", email=" + email
                + ", telefono=" + telefono + ", fotografia=" + fotografia
                + ", tipoUsuario=" + tipoUsuario + ", estatus=" + estatus + "]";
    }
}
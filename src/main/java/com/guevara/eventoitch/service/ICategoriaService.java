package com.guevara.eventoitch.service;

import com.guevara.eventoitch.model.Categoria;

import java.util.List;

// Aqui solo se declara QUE se puede hacer con las categorias.
// El COMO lo hace CategoriaServiceJPA; el controlador solo conoce esta interfaz
public interface ICategoriaService {

    // Todas las categorias activas
    List<Categoria> buscarTodasCategoria();

    // Busca por id SIN importar el estatus (uso interno)
    Categoria buscarCategoriaPorId(Integer id);

    // Busca por id solo si esta activa (para la barra de busqueda y para editar)
    Categoria buscarCategoriaActivaPorId(Integer id);

    // Busqueda con LIKE por nombre (solo activas)
    List<Categoria> buscarCategoriasPorNombre(String nombre);

    // Regresa false si ya existe una categoria ACTIVA con ese nombre.
    // Si existia pero estaba eliminada, la reactiva
    boolean guardarCategoria(Categoria categoria);

    // Actualiza una categoria que se esta EDITANDO.
    // Regresa false si el nombre nuevo ya lo tiene OTRA categoria
    boolean actualizarCategoria(Categoria categoria);

    // Borrado logico: estatus = 0.
    // Regresa false si la categoria la usa algun evento (no se elimina)
    boolean eliminarCategoria(Integer id);
}

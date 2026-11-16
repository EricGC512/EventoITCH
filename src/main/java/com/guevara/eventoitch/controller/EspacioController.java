package com.guevara.eventoitch.controller;

import com.guevara.eventoitch.model.EstadoEspacio;
import com.guevara.eventoitch.model.Espacio;
import com.guevara.eventoitch.model.TipoEspacio;
import com.guevara.eventoitch.service.IEspacioService;
import com.guevara.eventoitch.util.Utileria;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.validation.ObjectError;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

// Controlador del modulo de Espacios. Es parecido al de Categorias,
// pero ademas maneja la foto del lugar. Todas sus rutas empiezan con /espacio
@Controller
@RequestMapping("/espacio")
public class EspacioController {

    @Autowired
    private IEspacioService espacioService;

    // Ruta de la carpeta de imágenes definida en application.properties
    @Value("${eventoitch.ruta.imagenes}")
    private String rutaImagenes;

    // ===================== LISTAR =====================
    @GetMapping("/listarespacio")
    public String listar(Model model) {
        model.addAttribute("listaEspacio", espacioService.buscarTodosEspacios());
        return "espacio/listarEspacio";
    }

    // ===================== CREAR =====================
    @GetMapping("/crearespacio")
    public String mostrarFormularioCrear(Model model) {
        Espacio espacio = new Espacio();
        model.addAttribute("espacio", espacio);
        agregarCatalogos(model);
        return "espacio/formEspacio";
    }

    // Recibe el formulario de CREAR y de EDITAR (es el mismo formulario)
    // id vacio = espacio nuevo | id con valor (campo oculto) = se esta editando.
    // La foto llega aparte como MultipartFile; es opcional (required = false)
    @PostMapping("/guardarespacio")
    public String guardar(Espacio espacio, BindingResult result, Model model, RedirectAttributes attributes,
                          @RequestParam(value = "archivoImagen", required = false) MultipartFile multiPart) {
        if (result.hasErrors()) {
            for (ObjectError error : result.getAllErrors()) {
                System.out.println("Ocurrio un error: " + error.getDefaultMessage());
            }
            agregarCatalogos(model);
            return "espacio/formEspacio";
        }

        // trim() quita los espacios del inicio y del final,
        // asi "Explanada " y "Explanada" cuentan como el MISMO nombre al buscar repetidos
        if (espacio.getNombre() == null || espacio.getNombre().isBlank()) {
            model.addAttribute("error", "El nombre es obligatorio");
            agregarCatalogos(model);
            return "espacio/formEspacio";
        }
        espacio.setNombre(espacio.getNombre().trim());

        // Si el usuario selecciono una imagen, se guarda en disco y se asigna su nombre al espacio
        // imagen que tenia el espacio antes de editar (llega en el campo oculto *{fotoLugar})
        String imagenAnterior = espacio.getFotoLugar();
        boolean imagenCambio = false;
        if (multiPart != null && !multiPart.isEmpty()) {
            String nombreImagen = Utileria.guardarArchivo(multiPart, rutaImagenes);
            if (nombreImagen != null) {
                espacio.setFotoLugar(nombreImagen);
                imagenCambio = true;
            }
        }

        // El servicio regresa null si todo bien, o el texto del error
        String error;
        if (espacio.getId() == null) {
            // espacio nuevo
            error = espacioService.guardarEspacio(espacio);
        } else {
            // editar: revisa nombre repetido y que la capacidad alcance para sus eventos
            error = espacioService.actualizarEspacio(espacio);
        }

        if (error != null) {
            // no se guardo: se borra la imagen que se acaba de subir y el espacio regresa a la anterior
            if (imagenCambio) {
                Utileria.eliminarArchivo(espacio.getFotoLugar(), rutaImagenes);
                espacio.setFotoLugar(imagenAnterior);
            }
            model.addAttribute("error", error);
            agregarCatalogos(model);
            return "espacio/formEspacio";
        }

        // la imagen anterior se borra despues, solo si el registro se guardo sin errores
        if (imagenCambio) {
            Utileria.eliminarArchivo(imagenAnterior, rutaImagenes);
        }
        attributes.addFlashAttribute("msg", "Espacio guardado correctamente");
        System.out.println("Espacio guardado: " + espacio);
        return "redirect:/espacio/listarespacio";
    }

    // ===================== EDITAR =====================
    @GetMapping("/editarespacio/{id}")
    public String mostrarFormularioEditar(@PathVariable("id") Integer id, Model model) {
        Espacio espacio = espacioService.buscarEspacioActivoPorId(id);
        if (espacio == null) {
            return "redirect:/espacio/listarespacio";
        }
        model.addAttribute("espacio", espacio);
        agregarCatalogos(model);
        // se reutiliza el mismo formulario de alta, ya con los datos cargados
        return "espacio/formEspacio";
    }

    // ===================== ELIMINAR (borrado logico) =====================
    // El registro se queda en la BD con estatus 0 (asi se puede reactivar despues),
    // pero su foto si se borra de la carpeta para no dejar imagenes que ya nadie usa
    @GetMapping("/eliminarespacio")
    public String eliminar(@RequestParam("id") Integer id, RedirectAttributes attributes) {
        // Guardo el nombre de la foto ANTES de eliminar,
        // porque al eliminarlo el servicio le pone la imagen por defecto
        Espacio espacio = espacioService.buscarEspacioActivoPorId(id);
        String fotoAnterior = null;
        if (espacio != null) {
            fotoAnterior = espacio.getFotoLugar();
        }

        if (espacioService.eliminarEspacio(id)) {
            // Solo si de verdad se elimino, borro su foto del disco.
            // eliminarArchivo no hace nada si es null o si es noImagen.jpg (esa la comparten varios)
            Utileria.eliminarArchivo(fotoAnterior, rutaImagenes);
            System.out.println("Espacio eliminado (estatus 0): " + id);
            attributes.addFlashAttribute("msg", "Espacio eliminado correctamente");
        } else {
            attributes.addFlashAttribute("error", "No se puede eliminar el espacio porque tiene eventos asignados");
        }
        return "redirect:/espacio/listarespacio";
    }

    // ===================== BUSQUEDA =====================
    // URL: /espacio/buscarpornombre?nombre=cancha
    @GetMapping("/buscarpornombre")
    public String buscarPorNombre(@RequestParam("nombre") String nombre, Model model) {
        model.addAttribute("listaEspacio", espacioService.buscarEspaciosPorNombre(nombre));
        model.addAttribute("busqueda", "nombre contiene \"" + nombre + "\"");
        return "espacio/listarEspacio";
    }

    // ===================== METODO DE APOYO =====================
    // Manda los valores de los enums para llenar los <select> de tipo y estado
    private void agregarCatalogos(Model model) {
        model.addAttribute("tipos", TipoEspacio.values());
        model.addAttribute("estados", EstadoEspacio.values());
    }
}

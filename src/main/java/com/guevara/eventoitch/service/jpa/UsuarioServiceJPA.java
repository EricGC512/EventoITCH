package com.guevara.eventoitch.service.jpa;

import com.guevara.eventoitch.model.TipoUsuario;
import com.guevara.eventoitch.model.Usuario;
import com.guevara.eventoitch.repositorio.UsuarioRepository;
import com.guevara.eventoitch.service.IUsuarioService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.LinkedList;
import java.util.List;
import java.util.Optional;

@Service
public class UsuarioServiceJPA implements IUsuarioService {

    // Los tipos de usuario que se pueden inscribir a un evento.
    // List.of arma una lista que ya no se puede modificar
    private static final List<TipoUsuario> TIPOS_PARTICIPANTE =
            List.of(TipoUsuario.ESTUDIANTE, TipoUsuario.DOCENTE, TipoUsuario.INVITADO);

    @Autowired
    private UsuarioRepository repoUsuario;

    @Override
    public List<Usuario> buscarOrganizadores() {
        // Solo usuarios ORGANIZADOR que esten activos (para el formulario de eventos)
        return repoUsuario.findByTipoUsuarioAndEstatus(TipoUsuario.ORGANIZADOR, 1);
    }

    @Override
    public List<Usuario> buscarParticipantes() {
        return repoUsuario.findByTipoUsuarioInAndEstatusOrderByNombreAsc(TIPOS_PARTICIPANTE, 1);
    }

    @Override
    public List<Usuario> buscarParticipantes(String texto) {
        String buscado = texto.trim();
        List<Usuario> encontrados = repoUsuario
                .findByNombreContainingOrApellidosContainingOrNumeroControlContainingOrderByNombreAsc(buscado, buscado, buscado);
        // De lo que encontro la consulta, solo se quedan los que se pueden inscribir
        // (estudiantes, docentes e invitados activos; el organizador y los inactivos no)
        List<Usuario> participantes = new LinkedList<Usuario>();
        for (Usuario usuario : encontrados) {
            if (puedeInscribirse(usuario)) {
                participantes.add(usuario);
            }
        }
        return participantes;
    }

    @Override
    public Usuario buscarUsuarioPorId(Integer id) {
        Optional<Usuario> optional = repoUsuario.findById(id);
        if (optional.isPresent())
            return optional.get();
        return null;
    }

    @Override
    public boolean puedeInscribirse(Usuario usuario) {
        return usuario != null && usuario.getEstatus() == 1
                && TIPOS_PARTICIPANTE.contains(usuario.getTipoUsuario());
    }
}
